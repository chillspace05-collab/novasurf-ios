// Cloudflare Pages Function: GET /api/ip
// Mengembalikan IP + negara yang dilihat Cloudflare.
// Ini IP koneksi kamu ke Cloudflare, BUKAN IP proxy per profil.
export async function onRequest(context) {
  const ip = context.request.headers.get("CF-Connecting-IP") || "unknown";
  const country = context.request.cf?.country || "unknown";
  const colo = context.request.cf?.colo || "unknown";
  return new Response(JSON.stringify({ ip, country, colo, note: "IP ini adalah IP kamu ke Cloudflare, bukan IP proxy per-profil. Proxy per-profil hanya jalan di aplikasi iOS native." }, null, 2), {
    headers: { "content-type": "application/json" },
  });
}
