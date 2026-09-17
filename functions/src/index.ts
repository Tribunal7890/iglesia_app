import { onSchedule } from "firebase-functions/v2/scheduler";
import { onDocumentWritten } from "firebase-functions/v2/firestore";
import { defineSecret, defineString } from "firebase-functions/params";
import * as admin from "firebase-admin";
import { syncLiveStatus } from "./liveSync";
import { handleLiveDocWrite } from "./liveNotify";
import { LIVE_COLLECTION, LIVE_DOC_ID } from "./config";

export { sendManualNotification } from "./sendNotification";

admin.initializeApp();

const youtubeApiKey = defineSecret("YOUTUBE_API_KEY");
const youtubeChannelId = defineString("YOUTUBE_CHANNEL_ID");

/**
 * Revisa cada 15 minutos si el canal de la iglesia tiene una transmision
 * en vivo activa, y sincroniza el resultado con Firestore (que a su vez
 * dispara la notificacion FCM cuando corresponde).
 *
 * ¿Por que 15 minutos y no algo mas frecuente?
 * `search.list` (el unico endpoint que permite preguntar "¿este canal
 * esta en vivo?" sin conocer el videoId de antemano) cuesta 100 unidades
 * de cuota por llamada. La cuota diaria gratuita de la YouTube Data API
 * es de 10,000 unidades -> maximo 100 llamadas/dia. Cada 15 minutos son
 * 96 llamadas/dia, dejando margen para algun reintento.
 *
 * Si se necesita deteccion mas rapida (por ejemplo cada 2-5 minutos),
 * hay que pedir un aumento de cuota en Google Cloud Console
 * (APIs & Services -> YouTube Data API v3 -> Quotas), o restringir el
 * schedule a las horas en las que la iglesia suele transmitir.
 */
export const checkYoutubeLive = onSchedule(
  {
    schedule: "every 15 minutes",
    secrets: [youtubeApiKey],
  },
  async () => {
    await syncLiveStatus(youtubeApiKey.value(), youtubeChannelId.value());
  }
);

/**
 * Envia la notificacion del Live con proteccion contra duplicados.
 * Se dispara con CUALQUIER escritura a live/current -- tanto la de
 * `checkYoutubeLive` (arriba) como la del panel administrativo (Etapa
 * 5, escritura directa desde la app) -- centralizando en un solo lugar
 * la decision de notificar. Ver liveNotify.ts para la logica completa.
 */
export const onLiveDocWritten = onDocumentWritten(
  `${LIVE_COLLECTION}/${LIVE_DOC_ID}`,
  async (event) => {
    if (!event.data) return;
    await handleLiveDocWrite(event.data);
  }
);
