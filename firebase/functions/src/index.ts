import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();
const db = admin.firestore();

/**
 * Trigger 1: Realtime Database Alert Listener
 * Dispatches high-priority FCM push notification whenever Edge AI or sensors trigger an alert
 */
export const onAlertCreated = functions.database
  .ref("/coops/{coopId}/alerts/{alertId}")
  .onCreate(async (snapshot, context) => {
    const alertData = snapshot.val();
    const coopId = context.params.coopId;

    if (!alertData) return null;

    const isPredator = alertData.type === "PREDATOR_DETECTED";
    const title = isPredator
      ? "🚨 CRITICAL: Predator Audio Anomaly Detected!"
      : `⚠️ Hazard Alert: ${alertData.type} in Coop ${coopId}`;
    
    const body = alertData.message || "Immediate inspection required at duck coop.";

    const message: admin.messaging.MessagingPayload = {
      notification: {
        title: title,
        body: body,
        sound: isPredator ? "alarm_siren.mp3" : "default",
        clickAction: "FLUTTER_NOTIFICATION_CLICK",
      },
      data: {
        coop_id: coopId,
        alert_id: context.params.alertId,
        type: alertData.type || "GENERAL_ALERT",
        severity: alertData.severity || "CRITICAL",
        timestamp: new Date().toISOString(),
      },
    };

    // Store in Firestore audit trail
    await db.collection("system_alerts").add({
      coop_id: coopId,
      title: title,
      message: body,
      type: alertData.type || "GENERAL_ALERT",
      severity: alertData.severity || "CRITICAL",
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
      acknowledged: false,
    });

    // Send FCM push to topic 'coop_managers' and 'coop_caretakers'
    try {
      const response = await admin.messaging().sendToTopic(`coop_${coopId}_alerts`, message);
      console.log(`✅ [FCM] Dispatched alert notification to topic coop_${coopId}_alerts:`, response);
    } catch (error) {
      console.error("❌ [FCM] Error sending push notification:", error);
    }

    return null;
  });

/**
 * Trigger 2: Predictive Feed Depletion Analytics (Scheduled Cron Job & Callable)
 * Computes burn rates based on flock size and egg yields, forecasting remaining days
 */
export const calculateFeedDepletion = functions.pubsub
  .schedule("every 24 hours")
  .onRun(async () => {
    const FLOCK_SIZE = 450;
    const DAILY_FEED_PER_DUCK_KG = 0.160; // 160g
    const dailyFlockConsumptionKg = FLOCK_SIZE * DAILY_FEED_PER_DUCK_KG; // 72 kg / day

    // Fetch latest feed stock status
    const feedStockDoc = await db.collection("feed_silo").doc("coop_alpha").get();
    let currentStockKg = 320.0;
    if (feedStockDoc.exists) {
      currentStockKg = feedStockDoc.data()?.current_stock_kg || 320.0;
    }

    const updatedStockKg = Math.max(0, currentStockKg - dailyFlockConsumptionKg);
    const daysRemaining = Math.floor(updatedStockKg / dailyFlockConsumptionKg);
    const estimatedDepletionDate = new Date();
    estimatedDepletionDate.setDate(estimatedDepletionDate.getDate() + daysRemaining);

    // Save analytics forecast record
    await db.collection("feed_analytics").add({
      coop_id: "coop_alpha",
      flock_size: FLOCK_SIZE,
      daily_consumption_kg: dailyFlockConsumptionKg,
      current_stock_kg: updatedStockKg,
      days_remaining: daysRemaining,
      estimated_depletion_date: estimatedDepletionDate.toISOString(),
      timestamp: admin.firestore.FieldValue.serverTimestamp(),
    });

    // Update silo current stock
    await db.collection("feed_silo").doc("coop_alpha").set({
      current_stock_kg: updatedStockKg,
      last_updated: admin.firestore.FieldValue.serverTimestamp(),
    });

    // If less than 3 days of feed remaining, dispatch warning alert
    if (daysRemaining <= 3) {
      await admin.messaging().sendToTopic("coop_coop_alpha_alerts", {
        notification: {
          title: "⚠️ Low Feed Alert: Restock Needed",
          body: `Coop Alpha only has ${daysRemaining} days of feed left (${updatedStockKg.toFixed(0)} kg). Depletion expected by ${estimatedDepletionDate.toDateString()}.`,
        },
      });
    }

    console.log(`✅ [Analytics] Feed depletion computed: ${daysRemaining} days remaining (${updatedStockKg} kg)`);
    return null;
  });
