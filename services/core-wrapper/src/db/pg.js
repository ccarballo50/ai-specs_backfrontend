const { Pool } = require("pg");
const { cfg } = require("../config");

const pool = new Pool({
  host: cfg.pg.host,
  port: cfg.pg.port,
  database: cfg.pg.database,
  user: cfg.pg.user,
  password: cfg.pg.password,
  ssl: cfg.pg.ssl,
});

async function query(text, params) {
  return pool.query(text, params);
}

module.exports = { query };
