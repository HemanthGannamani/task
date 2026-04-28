const express = require('express');
const router = express.Router();
const { createHabit, getHabits, completeHabit } = require('../controllers/habitController');
const { protect } = require('../middleware/auth');

router.use(protect);

router.get('/', getHabits);
router.post('/', createHabit);
router.put('/:id/complete', completeHabit);

module.exports = router;
