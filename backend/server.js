const app = require("./src/app");
const { env } = require("./src/config/env");

app.listen(env.port, () => {
  console.log(`[server] interview evaluation backend listening on port ${env.port}`);
});
