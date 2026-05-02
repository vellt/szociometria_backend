require("dotenv").config();

const express = require("express");
const cors = require("cors");
const mysql = require("mysql2/promise");

const app = express();

app.use(cors());
app.use(express.json({ limit: "1mb" }));

/* ─── DB pool ─────────────────────────────────────────────────────── */
const pool = mysql.createPool({
  host: process.env.DB_HOST || "localhost",
  user: process.env.DB_USER || "root",
  password: process.env.DB_PASSWORD || "",
  database: process.env.DB_NAME || "szociometria",
  waitForConnections: true,
  connectionLimit: 10,
});

const ACCESS_PASSWORD = process.env.ADMIN_PASSWORD || "egy";

/* ─── Seed questions ──────────────────────────────────────────────── */
const QUESTIONS = [
  [1, "Kikkel vagy barátságban az osztályban?", "positive"],
  [2, "Kik a legjobb tanulók az osztályban?", "positive"],
  [3, "Viselkedésükkel, humorukkal kik tudják megnevettetni az osztályt?", "positive"],
  [4, "Kiket fegyelmeznek legtöbbször a tanárok?", "negative"],
  [5, "Osztálykirándulásra utazván vonaton, kikkel lennél legszívesebben egy fülkében?", "positive"],
  [6, "Kik azok, akiket a tanárok leginkább kedvelnek?", "positive"],
  [7, "Ha volna egy titkod, társaid közül ki(k)re bízhatnád?", "positive"],
  [8, "Egy osztálykarácsonyi műsort kik tudnák legjobban megszervezni?", "positive"],
  [9, "Kik a legügyesebbek valamilyen sportágban?", "positive"],
  [10, "Kik a leggyengébb tanulók az osztályban?", "negative"],
  [11, "Kik azok a fiúk, akik a legjobbak a lányoknál?", "positive"],
  [12, "Kik azok a lányok, akik a legjobbak a fiúknál?", "positive"],
  [13, "Ha egy iskolai órán a tanár(nő) nem tud bent lenni, ki(ke)t bízhatna meg a helyettesítésével?", "positive"],
  [14, "Ha születésnapi bulit rendeznél, kiket hívnál meg legszívesebben?", "positive"],
  [15, "Kik azok a társaid, akiket az osztályból a legtöbben kedvelnek?", "positive"],
  [16, "Kinek vannak a legjobb holmijai (öltözék, felszerelés)?", "positive"],
  [17, "Kik azok a társaid, akiket az osztályból a legkevésbé kedvelnek?", "negative"],
  [18, "Kik azok, akiknek gondolkodását, viselkedését sokan követik?", "positive"],
  [19, "Egy műveltségi vetélkedőn ki képviselhetné legjobban az osztályt?", "positive"],
  [20, "Kiről gondolod, hogy jól érvényesül majd az életben?", "positive"],
];

async function ensureQuestions() {
  for (const q of QUESTIONS) {
    await pool.query(
      "INSERT IGNORE INTO questions (id, text, type) VALUES (?, ?, ?)",
      q
    );
  }
}

/* ─── Routes ──────────────────────────────────────────────────────── */

app.get("/api/students", async (_req, res) => {
  try {
    const [rows] = await pool.query(
      "SELECT id, code, name, gender FROM students ORDER BY id LIMIT 40"
    );

    res.json({ students: rows });
  } catch (err) {
    console.error("Students DB error:", err);
    res.status(500).json({ error: "Adatbázis hiba" });
  }
});

app.get("/api/questions", async (_req, res) => {
  try {
    const [rows] = await pool.query(
      "SELECT id, text, type FROM questions ORDER BY id"
    );

    res.json({ questions: rows });
  } catch (err) {
    console.error("Questions DB error:", err);
    res.status(500).json({ error: "Adatbázis hiba" });
  }
});

app.get("/api/responses", async (_req, res) => {
  try {
    const [rows] = await pool.query(
      `SELECT 
         voter_student_id, 
         question_id, 
         target_student_id 
       FROM responses`
    );

    res.json({ responses: rows });
  } catch (err) {
    console.error("Responses DB error:", err);
    res.status(500).json({ error: "Adatbázis hiba" });
  }
});

app.post("/api/responses", async (req, res) => {
  const { voterStudentId, answers } = req.body;
  const voterId = Number(voterStudentId);

  if (!Number.isInteger(voterId) || !Array.isArray(answers)) {
    return res.status(400).json({ error: "Hibás kérés" });
  }

  const conn = await pool.getConnection();

  try {
    await conn.beginTransaction();

    const [existingRows] = await conn.query(
      "SELECT COUNT(*) AS cnt FROM responses WHERE voter_student_id = ?",
      [voterId]
    );

    if (existingRows[0].cnt > 0) {
      await conn.rollback();
      return res.status(409).json({
        error: "Ezt a kérdőívet már kitöltötted, nem lehet újra beküldeni."
      });
    }

    let inserted = 0;

    for (const a of answers) {
      const questionId = Number(a.questionId);
      const targetStudentId = Number(a.targetStudentId);

      if (!Number.isInteger(questionId) || !Number.isInteger(targetStudentId)) {
        continue;
      }

      if (targetStudentId === voterId) {
        continue;
      }

      await conn.query(
        `INSERT IGNORE INTO responses 
         (voter_student_id, question_id, target_student_id) 
         VALUES (?, ?, ?)`,
        [voterId, questionId, targetStudentId]
      );

      inserted++;
    }

    await conn.commit();

    res.json({
      ok: true,
      inserted,
    });
  } catch (err) {
    await conn.rollback();
    console.error("Save responses DB error:", err);
    res.status(500).json({ error: "Adatbázis hiba" });
  } finally {
    conn.release();
  }
});

app.post("/api/auth/name-access", async (req, res) => {
  const { password } = req.body;

  if (!password || password !== ACCESS_PASSWORD) {
    return res.status(401).json({ error: "Hibás jelszó" });
  }

  try {
    const [students] = await pool.query(
      "SELECT id, code, name, gender FROM students ORDER BY id LIMIT 40"
    );

    res.json({
      token: "name-access-granted",
      students,
    });
  } catch (err) {
    console.error("Name access DB error:", err);
    res.status(500).json({ error: "Adatbázis hiba" });
  }
});

/* ─── Boot ────────────────────────────────────────────────────────── */
const PORT = Number(process.env.PORT || 3001);

ensureQuestions()
  .then(() => {
    app.listen(PORT, () => {
      console.log(`Szociometria API → http://localhost:${PORT}`);
    });
  })
  .catch((err) => {
    console.error("Indítási hiba:", err);
    process.exit(1);
  });