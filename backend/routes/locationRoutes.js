const express = require('express');
const router = express.Router();
const { updateLocation, getTeamLocations } = require('../controllers/locationController');
const { protect, authorize } = require('../middleware/auth');

router.use(protect);

router.put('/update', updateLocation);
router.get('/team', authorize('admin', 'manager'), getTeamLocations);

module.exports = router;
