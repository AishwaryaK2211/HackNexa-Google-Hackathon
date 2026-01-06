const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

const db = admin.firestore();

// SOS escalation logic
exports.sosAlertCreated = functions.firestore
  .document('sos_alerts/{alertId}')
  .onCreate(async (snap, context) => {
    const sosAlert = snap.data();
    const alertId = context.params.alertId;

    console.log(`New SOS alert created: ${alertId}`);

    // Send push notification to admin/users
    const payload = {
      notification: {
        title: 'SOS Alert Triggered!',
        body: `Emergency SOS alert from ${sosAlert.userName || 'Unknown'} at ${sosAlert.locationAddress || 'Unknown location'}`,
        icon: 'sos-icon',
        sound: 'default'
      },
      data: {
        alertId: alertId,
        userId: sosAlert.userId,
        location: JSON.stringify(sosAlert.location),
        timestamp: sosAlert.timestamp.toDate().toISOString()
      }
    };

    // Send to admin topic
    await admin.messaging().sendToTopic('admin', payload);

    // Send to nearby users (within a radius)
    await sendAlertToNearbyUsers(sosAlert);

    // Update user's emergency status
    await db.collection('users').doc(sosAlert.userId).update({
      inEmergency: true,
      lastSosAlert: admin.firestore.FieldValue.serverTimestamp()
    });

    return null;
  });

// Function to send alerts to nearby users
async function sendAlertToNearbyUsers(sosAlert) {
  try {
    const usersSnapshot = await db.collection('users').get();
    const sosLocation = sosAlert.location;
    
    for (const doc of usersSnapshot.docs) {
      const user = doc.data();
      if (user.location && user.uid !== sosAlert.userId) {
        const distance = calculateDistance(
          sosLocation.latitude, 
          sosLocation.longitude,
          user.location.latitude,
          user.location.longitude
        );
        
        // Send alert to users within 2km radius
        if (distance <= 2) {
          const payload = {
            notification: {
              title: 'Emergency Nearby!',
              body: `SOS alert triggered near your location`,
              icon: 'sos-icon',
              sound: 'default'
            },
            data: {
              type: 'sos_nearby',
              alertId: sosAlert.id,
              distance: distance.toFixed(2)
            }
          };
          
          // Send to user's FCM token if available
          if (user.fcmToken) {
            await admin.messaging().sendToDevice(user.fcmToken, payload);
          }
        }
      }
    }
  } catch (error) {
    console.error('Error sending alerts to nearby users:', error);
  }
}

// Calculate distance between two coordinates (in kilometers)
function calculateDistance(lat1, lon1, lat2, lon2) {
  const R = 6371; // Radius of the Earth in kilometers
  const dLat = deg2rad(lat2 - lat1);
  const dLon = deg2rad(lon2 - lon1);
  const a = 
    Math.sin(dLat/2) * Math.sin(dLat/2) +
    Math.cos(deg2rad(lat1)) * Math.cos(deg2rad(lat2)) * 
    Math.sin(dLon/2) * Math.sin(dLon/2); 
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a)); 
  return R * c; // Distance in kilometers
}

function deg2rad(deg) {
  return deg * (Math.PI/180);
}

// Report created - update zone risk
exports.reportCreated = functions.firestore
  .document('reports/{reportId}')
  .onCreate(async (snap, context) => {
    const report = snap.data();
    const reportId = context.params.reportId;

    console.log(`New safety report created: ${reportId}`);

    // Update zone risk based on report
    if (report.location && report.riskLevel) {
      await updateZoneRisk(report.location, report.riskLevel, report.timestamp);
    }

    // Send notification about new report
    const payload = {
      notification: {
        title: 'Safety Report Added',
        body: `New safety concern reported in ${report.locationAddress || 'an area'}`,
      },
      data: {
        type: 'safety_report',
        reportId: reportId
      }
    };

    await admin.messaging().sendToTopic('admin', payload);

    return null;
  });

// Update zone risk based on new report
async function updateZoneRisk(location, riskLevel, timestamp) {
  try {
    // Find the zone that contains this location
    const zonesSnapshot = await db.collection('zones').get();
    let targetZone = null;
    let minDistance = Infinity;

    for (const zoneDoc of zonesSnapshot.docs) {
      const zone = zoneDoc.data();
      if (zone.center) {
        const distance = calculateDistance(
          location.latitude,
          location.longitude,
          zone.center.latitude,
          zone.center.longitude
        );
        
        if (distance < minDistance && distance <= (zone.radius || 5)) { // Default 5km radius
          minDistance = distance;
          targetZone = zoneDoc;
        }
      }
    }

    if (targetZone) {
      // Update the zone's risk score
      const zoneRef = targetZone.ref;
      const zoneData = targetZone.data();
      
      // Calculate new risk score based on existing score and new report
      const currentRisk = zoneData.riskScore || 0;
      const reportWeight = getRiskWeight(riskLevel, timestamp);
      const newRiskScore = currentRisk + reportWeight;
      
      await zoneRef.update({
        riskScore: newRiskScore,
        lastUpdated: admin.firestore.FieldValue.serverTimestamp(),
        reportCount: admin.firestore.FieldValue.increment(1)
      });
      
      console.log(`Zone risk updated: ${newRiskScore}`);
    } else {
      // Create a new zone if none exists nearby
      await createNewZone(location, riskLevel, timestamp);
    }
  } catch (error) {
    console.error('Error updating zone risk:', error);
  }
}

// Get risk weight based on risk level and time
function getRiskWeight(riskLevel, timestamp) {
  // Base weights: low=1, medium=2, high=3
  let baseWeight = 1;
  if (riskLevel === 'medium') baseWeight = 2;
  else if (riskLevel === 'high') baseWeight = 3;
  
  // Apply time decay factor (reports get less relevant over time)
  const now = new Date();
  const reportTime = timestamp.toDate();
  const hoursDiff = (now - reportTime) / (1000 * 60 * 60);
  
  // Risk weight decreases over time (half-life of about 30 days)
  const timeFactor = Math.exp(-hoursDiff / (30 * 24));
  
  return baseWeight * timeFactor;
}

// Create a new zone if none exists nearby
async function createNewZone(location, riskLevel, timestamp) {
  try {
    const reportWeight = getRiskWeight(riskLevel, timestamp);
    
    await db.collection('zones').add({
      center: location,
      radius: 2, // 2km radius
      riskScore: reportWeight,
      riskLevel: getRiskLevelFromScore(reportWeight),
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      lastUpdated: admin.firestore.FieldValue.serverTimestamp(),
      reportCount: 1
    });
    
    console.log('New zone created for location:', location);
  } catch (error) {
    console.error('Error creating new zone:', error);
  }
}

// Convert risk score to risk level
function getRiskLevelFromScore(riskScore) {
  if (riskScore < 2) return 'low';
  if (riskScore < 5) return 'medium';
  return 'high';
}

// Risk recalculation trigger (scheduled function)
exports.dailyRiskRecalculation = functions.pubsub
  .schedule('every 24 hours from 00:00 to 23:59')
  .timeZone('UTC')
  .onRun(async (context) => {
    console.log('Running daily risk recalculation...');
    
    try {
      const zonesSnapshot = await db.collection('zones').get();
      
      for (const zoneDoc of zonesSnapshot.docs) {
        const zone = zoneDoc.data();
        const zoneRef = zoneDoc.ref;
        
        // Apply time decay to risk scores
        const currentRisk = zone.riskScore || 0;
        const decayFactor = 0.95; // Reduce risk by 5% daily for old reports
        const decayedRisk = currentRisk * decayFactor;
        
        // Update zone with decayed risk score
        await zoneRef.update({
          riskScore: decayedRisk,
          riskLevel: getRiskLevelFromScore(decayedRisk),
          lastUpdated: admin.firestore.FieldValue.serverTimestamp()
        });
      }
      
      console.log('Daily risk recalculation completed');
      return null;
    } catch (error) {
      console.error('Error in daily risk recalculation:', error);
      return null;
    }
  });

// User location updates - for live tracking
exports.userLocationUpdated = functions.firestore
  .document('users/{userId}/location_history/{locationId}')
  .onCreate(async (snap, context) => {
    const locationData = snap.data();
    const userId = context.params.userId;

    console.log(`Location updated for user: ${userId}`);

    // Check if user is in a high-risk zone
    const inHighRiskZone = await checkUserInHighRiskZone(locationData);
    
    if (inHighRiskZone) {
      // Send warning notification
      const userDoc = await db.collection('users').doc(userId).get();
      const user = userDoc.data();
      
      if (user && user.fcmToken) {
        const payload = {
          notification: {
            title: 'High Risk Area Detected',
            body: 'You are entering or currently in a high-risk area. Please take precautions.',
          },
          data: {
            type: 'risk_warning',
            riskLevel: 'high'
          }
        };
        
        await admin.messaging().sendToDevice(user.fcmToken, payload);
      }
    }

    return null;
  });

// Check if user location is in high-risk zone
async function checkUserInHighRiskZone(location) {
  try {
    const zonesSnapshot = await db.collection('zones').where('riskLevel', '==', 'high').get();
    
    for (const zoneDoc of zonesSnapshot.docs) {
      const zone = zoneDoc.data();
      if (zone.center) {
        const distance = calculateDistance(
          location.latitude,
          location.longitude,
          zone.center.latitude,
          zone.center.longitude
        );
        
        if (distance <= (zone.radius || 5)) {
          return true;
        }
      }
    }
    
    return false;
  } catch (error) {
    console.error('Error checking high-risk zones:', error);
    return false;
  }
}

// Analytics generation
exports.generateAnalytics = functions.pubsub
  .schedule('every 1 hours from 00:00 to 23:59')
  .timeZone('UTC')
  .onRun(async (context) => {
    console.log('Generating analytics...');
    
    try {
      // Calculate daily statistics
      const now = new Date();
      const startOfDay = new Date(now.getFullYear(), now.getMonth(), now.getDate());
      const endOfDay = new Date(startOfDay);
      endOfDay.setDate(endOfDay.getDate() + 1);
      
      // Get reports for today
      const reportsSnapshot = await db.collection('reports')
        .where('timestamp', '>=', startOfDay)
        .where('timestamp', '<', endOfDay)
        .get();
      
      // Get SOS alerts for today
      const sosSnapshot = await db.collection('sos_alerts')
        .where('timestamp', '>=', startOfDay)
        .where('timestamp', '<', endOfDay)
        .get();
      
      // Get zones with high risk
      const highRiskZonesSnapshot = await db.collection('zones')
        .where('riskLevel', '==', 'high')
        .get();
      
      // Store analytics
      await db.collection('analytics').add({
        date: admin.firestore.Timestamp.fromDate(startOfDay),
        reportCount: reportsSnapshot.size,
        sosCount: sosSnapshot.size,
        highRiskZonesCount: highRiskZonesSnapshot.size,
        createdAt: admin.firestore.FieldValue.serverTimestamp()
      });
      
      console.log('Analytics generated successfully');
      return null;
    } catch (error) {
      console.error('Error generating analytics:', error);
      return null;
    }
  });

// Admin alerts for critical situations
exports.criticalSituationDetected = functions.firestore
  .document('sos_alerts/{alertId}')
  .onCreate(async (snap, context) => {
    const sosAlert = snap.data();
    const alertId = context.params.alertId;

    // Check if this is a critical situation (multiple SOS alerts in same area)
    if (sosAlert.location) {
      const recentAlertsSnapshot = await db.collection('sos_alerts')
        .where('timestamp', '>', admin.firestore.Timestamp.fromDate(
          new Date(Date.now() - 30 * 60 * 1000) // Last 30 minutes
        ))
        .get();
      
      let alertsInArea = 0;
      for (const alertDoc of recentAlertsSnapshot.docs) {
        const alert = alertDoc.data();
        if (alert.location) {
          const distance = calculateDistance(
            sosAlert.location.latitude,
            sosAlert.location.longitude,
            alert.location.latitude,
            alert.location.longitude
          );
          
          if (distance <= 1) { // Within 1km
            alertsInArea++;
          }
        }
      }
      
      // If multiple alerts in same area, send admin alert
      if (alertsInArea >= 3) {
        const payload = {
          notification: {
            title: 'CRITICAL: Multiple SOS Alerts in Area',
            body: `Multiple emergency alerts detected in the same area. Immediate attention required.`,
          },
          data: {
            type: 'critical_situation',
            alertCount: alertsInArea.toString(),
            area: sosAlert.locationAddress || 'Unknown area'
          }
        };
        
        await admin.messaging().sendToTopic('admin', payload);
      }
    }

    return null;
  });

// Export user data for compliance
exports.exportUserData = functions.https.onCall(async (data, context) => {
  // Ensure user is authenticated
  if (!context.auth) {
    throw new functions.https.HttpsError('unauthenticated', 'User must be authenticated');
  }

  const userId = data.userId || context.auth.uid;
  
  // Fetch user data
  const userDoc = await db.collection('users').doc(userId).get();
  if (!userDoc.exists) {
    throw new functions.https.HttpsError('not-found', 'User not found');
  }
  
  const userData = userDoc.data();
  
  // Fetch user's reports
  const reportsSnapshot = await db.collection('reports')
    .where('userId', '==', userId)
    .get();
  
  // Fetch user's SOS alerts
  const sosSnapshot = await db.collection('sos_alerts')
    .where('userId', '==', userId)
    .get();
  
  return {
    user: userData,
    reports: reportsSnapshot.docs.map(doc => doc.data()),
    sosAlerts: sosSnapshot.docs.map(doc => doc.data()),
    exportedAt: new Date().toISOString()
  };
});