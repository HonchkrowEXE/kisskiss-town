/**
 * IMPORTANT:
 * ---------
 * Do not manually edit this file if you'd like to host your server on Colyseus Cloud
 *
 * If you're self-hosting (without Colyseus Cloud), you can manually
 * instantiate a Colyseus Server as documented here:
 *
 * See: https://docs.colyseus.io/server/api/#constructor-options
 */
import { listen } from "@colyseus/tools";

// Import Colyseus config
import app from "./app.config.js";

// Create and listen on 2567 (or PORT environment variable.)
const server = await listen(app);

// 前端連伺服器的網址開頭是 /colyseus（開發時由 Vite 拿掉）；正式環境沒有 Vite，在這裡拿掉。
// 要排在 Colyseus 自己的配對路由前面，所以掛在最底層的 HTTP 伺服器上。WebSocket 只看網址最後兩段，不受影響。
// 開發時不拿：本機直連 2567 的 /colyseus 是 Colyseus 的 monitor
if (process.env.NODE_ENV === "production") {
    server.transport.server?.prependListener("request", (req) => {
        if (req.url?.startsWith("/colyseus/")) req.url = req.url.slice("/colyseus".length);
    });
}
