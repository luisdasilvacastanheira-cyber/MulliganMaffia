/**
 * Optionele Cloud Functions-starter voor GolfGroep.
 *
 * De Flutter-client schrijft alleen een document in de collectie `notifications`.
 * Deze functie luistert daarop en verstuurt het feitelijke FCM-bericht naar
 * het topic `group_{groupId}`, waar de leden van die groep op subscriben.
 *
 * Deploy:  firebase deploy --only functions
 */
const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { getMessaging } = require("firebase-admin/messaging");

initializeApp();

exports.sendGroupNotification = onDocumentCreated(
  "notifications/{notificationId}",
  async (event) => {
    const data = event.data?.data();
    if (!data) return;

    const { groupId, title, message } = data;
    if (!groupId) return;

    await getMessaging().send({
      topic: `group_${groupId}`,
      notification: { title: title ?? "GolfGroep", body: message ?? "" },
      data: { groupId: String(groupId) },
    });
  }
);
