const express = require("express");
const { evaluateInterview } = require("../controllers/evaluateInterviewController");

const router = express.Router();

router.post("/evaluateInterview", evaluateInterview);

module.exports = router;
