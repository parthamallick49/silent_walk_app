const express = require("express");
const router = express.Router();
const { authRequired } = require("../middleware/auth");
const ctrl = require("../controllers/alertController");

router.use(authRequired);
router.post("/", ctrl.raiseAlert);

module.exports = router;
