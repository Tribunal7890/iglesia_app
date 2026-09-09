import * as admin from "firebase-admin";
import { findActiveLive } from "./youtube";
import { LIVE_COLLECTION, LIVE_DOC_ID, FCM_TOPIC_LIVE } from "./config";

/**
 * Consulta YouTube, compara con lo que ya hay en Firestore, y:
 * - Si hay un live nuevo (no habia antes, o cambio el videoId): actualiza
 *   Firestore y dispara la notificacion FCM.
 * - Si sigue el mismo live activo: solo actualiza `updatedAt` (sin
 *   volver a notificar).
 * - Si el live que estaba activo ya termino: marca `isLive: false`.
 * - Si no hay live y tampoco lo habia antes: no hace nada (evita
 *   escrituras innecesarias a Firestore).
 */
export async function syncLiveStatus(
  apiKey: string,
  channelId: string
): Promise<void> {
  const db = admin.firestore();
  const docRef = db.collection(LIVE_COLLECTION).doc(LIVE_DOC_ID);

  const [liveResult, currentSnap] = await Promise.all([
    findActiveLive(apiKey, channelId),
    docRef.get(),
  ]);

  const currentData = currentSnap.data();
  const wasLive = currentSnap.exists && currentData?.isLive === true;
  const now = admin.firestore.FieldValue.serverTimestamp();

  if (liveResult) {
    const isNewLive = !wasLive || currentData?.videoId !== liveResult.videoId;

    await docRef.set(
      {
        videoId: liveResult.videoId,
        liveUrl: `https://www.youtube.com/watch?v=${liveResult.videoId}`,
        title: liveResult.title,
        thumbnail: liveResult.thumbnail,
        isLive: true,
        updatedAt: now,
        ...(isNewLive ? { startedAt: now } : {}),
      },
      { merge: true }
    );

    if (isNewLive) {
      await admin.messaging().send({
        topic: FCM_TOPIC_LIVE,
        notification: {
          title: "🔴 Estamos en vivo",
          body: "La transmision de la iglesia ya comenzo. Toca aqui para verla.",
        },
        data: { route: "/live" },
      });
    }
    return;
  }

  if (wasLive) {
    await docRef.set({ isLive: false, updatedAt: now }, { merge: true });
  }
}
