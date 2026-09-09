export interface YoutubeLiveResult {
  videoId: string;
  title: string;
  thumbnail: string;
}

interface YoutubeSearchResponse {
  items?: Array<{
    id: { videoId: string };
    snippet: {
      title: string;
      thumbnails: {
        high?: { url: string };
        medium?: { url: string };
        default?: { url: string };
      };
    };
  }>;
}

/**
 * Busca si el canal tiene una transmision en vivo activa ahora mismo.
 *
 * Usa `search.list` con `eventType=live`, que es la unica forma de la
 * YouTube Data API para preguntar "¿este canal esta en vivo?" sin
 * conocer de antemano el videoId. Cuesta 100 unidades de cuota por
 * llamada (ver el comentario sobre el schedule en index.ts).
 *
 * Devuelve `null` si no hay ninguna transmision activa en este momento.
 */
export async function findActiveLive(
  apiKey: string,
  channelId: string
): Promise<YoutubeLiveResult | null> {
  const url = new URL("https://www.googleapis.com/youtube/v3/search");
  url.searchParams.set("part", "snippet");
  url.searchParams.set("channelId", channelId);
  url.searchParams.set("eventType", "live");
  url.searchParams.set("type", "video");
  url.searchParams.set("key", apiKey);

  const response = await fetch(url.toString());

  if (!response.ok) {
    const body = await response.text();
    throw new Error(`YouTube Data API respondio ${response.status}: ${body}`);
  }

  const data = (await response.json()) as YoutubeSearchResponse;

  if (!data.items || data.items.length === 0) {
    return null;
  }

  const item = data.items[0];
  const thumbnail =
    item.snippet.thumbnails.high?.url ??
    item.snippet.thumbnails.medium?.url ??
    item.snippet.thumbnails.default?.url ??
    "";

  return {
    videoId: item.id.videoId,
    title: item.snippet.title,
    thumbnail,
  };
}
