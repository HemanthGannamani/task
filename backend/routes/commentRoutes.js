const express = require('express');
const router = express.Router();
const { addComment, getTaskComments } = require('../controllers/commentController');
const { protect } = require('../middleware/auth');

router.post('/', protect, addComment);
router.get('/task/:id', protect, getTaskComments);

module.exports = router;
