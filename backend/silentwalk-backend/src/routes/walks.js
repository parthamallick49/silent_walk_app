const express = require("express");
const router = express.Router();
const { authRequired } = require("../middleware/auth");
const ctrl = require("../controllers/walkController");

router.use(authRequired);
router.post("/", ctrl.startWalk);
router.post("/:sessionId/locations", ctrl.addLocations);
router.patch("/:sessionId/end", ctrl.endWalk);
router.get("/", ctrl.getSessionsForUser);

module.exports = router;
