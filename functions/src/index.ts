import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

admin.initializeApp();

// Bildirim gönderme fonksiyonu
export const sendNotification = functions.firestore
    .document("notifications/{notificationId}")
    .onCreate(async (snapshot, context) => {
      const data = snapshot.data();
      
      // Notification zaten gönderildiyse tekrar gönderme
      if (data.sent) {
        return null;
      }

      const message = {
        token: data.token,
        notification: {
          title: data.title,
          body: data.body,
        },
        data: data.data || {},
        android: {
          priority: "high" as const,
          notification: {
            sound: "default",
            color: "#6200EA",
          },
        },
        apns: {
          payload: {
            aps: {
              sound: "default",
              badge: 1,
            },
          },
        },
      };

      try {
        await admin.messaging().send(message);
        
        // Bildirim gönderildi olarak işaretle
        await snapshot.ref.update({sent: true});
        
        console.log("Notification sent successfully");
        return null;
      } catch (error) {
        console.error("Error sending notification:", error);
        return null;
      }
    });
