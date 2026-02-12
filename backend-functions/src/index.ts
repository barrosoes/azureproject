import http from "node:http";

// Minimal local server placeholder.
// In Azure, this repo is intended to be hosted as Azure Functions and exposed via APIM.

const port = Number(process.env.PORT || 7071);
const server = http.createServer((req, res) => {
  if (!req.url) {
    res.statusCode = 400;
    res.end("Bad Request");
    return;
  }

  if (req.url.startsWith("/api/health")) {
    res.setHeader("content-type", "application/json");
    res.end(JSON.stringify({ ok: true }));
    return;
  }

  res.statusCode = 404;
  res.end("Not Found");
});

server.listen(port, () => {
  // eslint-disable-next-line no-console
  console.log(`backend-functions listening on :${port}`);
});

