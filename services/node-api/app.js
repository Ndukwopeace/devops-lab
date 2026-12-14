const express = require("express");
const pool = require("./database");

const app = express();

app.get("/", (req, res) => {
    res.json({ message: "Node.js API is running" });
});

app.get("/health", (req, res) => {
    res.json({ status: "healthy" });
});

app.get("/ready", async (req, res) => {
    try {
        await pool.query("SELECT 1");
        res.json({ status: "ready" });
    } catch (error) {
        console.error("Database readiness error:", error.message);

        res.status(503).json({
            status: "unavailable"
        });
    }
});

module.exports = app;