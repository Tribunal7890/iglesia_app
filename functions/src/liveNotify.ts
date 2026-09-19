import * as admin from "firebase-admin";
import type { Change } from "firebase-functions/v2/firestore";
import type { DocumentSnapshot } from "firebase-admin/firestore";
import { FCM_TOPIC_LIVE, FCM_ANDROID_CHANNEL_ID } from "./config";

/**
 * Se dispara con cada escritura a `live/current` -- tanto la Cloud
 * Function automatica (YouTube Data API) como el panel administrativo
 * (configuracion manual, Etapa 5) escriben ahi, asi que este es el
 * UNICO lugar donde se decide si corresponde notificar. Evita
 * notificaciones duplicadas comparando el `videoId` actual contra
 * `notifiedVideoId` (el ultimo que ya se notifico): si coinciden, no
 * se reenvia, aunque el documento se vuelva a escribir por otro motivo
 * (por ejemplo, la Cloud Function actualizando `updatedAt` cada 15 min,
 * o el admin cambiando solo el titulo).
 */
export async function handleLiveDocWrite(
  change: Change<DocumentSnapshot>
): Promise<void> {
  const after = change.after.data();
  if (!after) return; // el documento se borro: nada que notificar

  const isLive = after.isLive === true;
  const notifyUsers = after.notifyUsers === true;
  const videoId = (after.videoId as string | undefined) ?? "";
  const notifiedVideoId = (after.notifiedVideoId as string | undefined) ?? "";

  if (!isLive || !notifyUsers || !videoId || videoId === notifiedVideoId) {
    return;
  }

  await admin.messaging().send({
    topic: FCM_TOPIC_LIVE,
    notification: {
      title: "🔴 Estamos en vivo",
      body: "La Iglesia está transmitiendo en vivo. Únete ahora.",
    },
    android: {
      priority: "high",
      notification: {
        // Debe coincidir con el canal creado del lado de Flutter
        // (AppConstants.fcmAndroidChannelId / FcmService._createAndroidChannel)
        // para que la notificacion aparezca como "heads-up" (arriba de
        // la pantalla), no solo en la barra de estado.
        channelId: FCM_ANDROID_CHANNEL_ID,
        priority: "high",
      },
    },
    data: {
      // Distingue este tipo de notificacion del de "notificacion
      // general" (Etapa 7), para que la app sepa a donde navegar.
      type: "live",
      route: "/home",
    },
  });

  // Marca este videoId como ya notificado. Esta misma escritura vuelve
  // a disparar este trigger, pero en esa segunda pasada
  // `videoId === notifiedVideoId` y la funcion no hace nada mas -- no
  // es un loop infinito.
  await change.after.ref.set({ notifiedVideoId: videoId }, { merge: true });
}
