const express = require("express");
const router = express.Router();
const { authRequired } = require("../middleware/auth");
const ctrl = require("../controllers/userController");

router.use(authRequired);
router.post("/add-guardian", ctrl.addGuardian);
router.get("/me", ctrl.getProfile);

module.exports = router;
