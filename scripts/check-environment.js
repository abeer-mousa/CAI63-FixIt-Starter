// Infrastructure test; not the PC2.2 Sequelize solution.
require("dotenv").config({ quiet: true });
const mysql = require("mysql2/promise");
(async () => {
  let db;
  try {
    db = await mysql.createConnection({
      host: process.env.DB_HOST,
      port: Number(process.env.DB_PORT),
      user: process.env.DB_USER,
      password: process.env.DB_PASSWORD,
      database: process.env.DB_NAME,
      connectTimeout: 2000
    });
    await db.query("SELECT 1");
    console.log("Node.js: " + process.version);
    console.log("MySQL environment ready");
  } catch (err) {
    console.error("Readiness check failed: " + (err.code || "connection error"));
    process.exitCode = 1;
  } finally {
    if (db) await db.end();
  }
})();
