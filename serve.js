// YBST yerel sunucu: node serve.js  ->  http://localhost:5174
const http = require("http"), fs = require("fs"), path = require("path");
const types = { ".html": "text/html; charset=utf-8", ".sql": "text/plain; charset=utf-8" };
http.createServer((req, res) => {
  const name = req.url === "/" ? "index.html" : path.basename(req.url.split("?")[0]);
  const f = path.join(__dirname, name);
  if (!fs.existsSync(f)) { res.writeHead(404); return res.end("yok"); }
  res.writeHead(200, { "Content-Type": types[path.extname(f)] || "text/plain", "Access-Control-Allow-Origin": "*" });
  fs.createReadStream(f).pipe(res);
}).listen(5174, "127.0.0.1", () => console.log("http://localhost:5174"));
