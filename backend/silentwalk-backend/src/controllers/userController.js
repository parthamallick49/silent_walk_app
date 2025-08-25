const User = require("../models/User");

/**
 * Add a guardian to current user (walker adds guardian)
 * body: { guardianEmailOrPhone }
 */
exports.addGuardian = async (req, res, next) => {
  try {
    const meId = req.user.id;
    const { guardianEmailOrPhone } = req.body;
    if (!guardianEmailOrPhone) return res.status(400).json({ error: "missing guardian identifier" });
    const g = await User.findOne({ $or: [{ email: guardianEmailOrPhone }, { phone: guardianEmailOrPhone }] });
    if (!g) return res.status(404).json({ error: "Guardian user not found (they must register first)" });

    // add guardian to me
    await User.findByIdAndUpdate(meId, { $addToSet: { guardians: g._id } });
    // add me to guardian's walkers list
    await User.findByIdAndUpdate(g._id, { $addToSet: { walkers: meId } });

    res.json({ ok: true, guardian: { id: g._id, name: g.name, email: g.email, phone: g.phone } });
  } catch (err) { next(err); }
};

exports.getProfile = async (req, res, next) => {
  try {
    const me = await User.findById(req.user.id).select("-passwordHash").lean();
    res.json({ user: me });
  } catch (err) { next(err); }
};
