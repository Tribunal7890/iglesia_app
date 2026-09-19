import { onCall, HttpsError } from "firebase-functions/v2/https";
import * as admin from "firebase-admin";
import { FCM_TOPIC_LIVE, FCM_ANDROID_CHANNEL_ID } from "./config";

interface SendNotificationData {
  title?: string;
  message?: string;
}

/**
 * Notificacion manual, totalmente independiente del Live (funciona
 * aunque no exista, este desactivado, o ya haya terminado).
 *
 * Es una Cloud Function callable (no una escritura directa a Firestore
 * desde Flutter) porque enviar FCM requiere el Admin SDK, que nunca
 * debe vivir en el cliente. La funcion verifica DOS cosas antes de
 * enviar nada:
 * 1. Que haya alguien autenticado (`request.auth`).
 * 2. Que ese uid este en `admins/{uid}` con `active == true` -- la
 *    misma verificacion que hace la app, pero repetida aca del lado
 *    del servidor, porque un usuario malicioso podria intentar invocar
 *    esta funcion directamente sin pasar por la UI del panel. Las
 *    reglas de Firestore no protegen esto (no es una escritura a
 *    Firestore desde el cliente), asi que la verificacion tiene que
 *    vivir aca.
 */
export const sendManualNotification = onCall<SendNotificationData>(
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Debes iniciar sesión.");
    }

    const adminSnap = await admin
      .firestore()
      .collection("admins")
      .doc(request.auth.uid)
      .get();
    const adminData = adminSnap.data();

    if (!adminSnap.exists || adminData?.active !== true) {
      throw new HttpsError(
        "permission-denied",
        "No tienes permisos de administrador."
      );
    }

    const title = (request.data.title ?? "").trim();
    const message = (request.data.message ?? "").trim();

    if (!title || !message) {
      throw new HttpsError(
        "invalid-argument",
        "Título y mensaje son obligatorios."
      );
    }

    // Reutiliza el mismo topic que ya usan las notificaciones del Live
    // (todos los usuarios de la app ya estan suscritos ahi desde que
    // abren la app por primera vez -- no hace falta un segundo topic
    // ni una segunda suscripcion del lado de Flutter). El campo `type`
    // es lo que distingue una notificacion general de una del Live.
    await admin.messaging().send({
      topic: FCM_TOPIC_LIVE,
      notification: { title, body: message },
      android: {
        priority: "high",
        notification: {
          // Mismo canal que el aviso automatico del Live (ver
          // liveNotify.ts): sin esto, esta notificacion apareceria con
          // prioridad normal en vez de "heads-up".
          channelId: FCM_ANDROID_CHANNEL_ID,
          priority: "high",
        },
      },
      data: {
        type: "general",
        route: "/home",
      },
    });

    return { success: true };
  }
);
