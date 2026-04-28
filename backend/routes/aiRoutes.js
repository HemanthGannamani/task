const express = require('express');
const router = express.Router();
const { parseTask, generateReport, getRevenueForecast, getDailyBriefing, getWorkloadAnalysis, getSmartSchedule, getGrowthPlan, semanticSearch, suggestDelegate } = require('../controllers/aiController');
const { protect, checkPlan } = require('../middleware/auth');

router.use(protect);

router.post('/parse-task', parseTask);
router.post('/generate-report', generateReport);
router.post('/search', semanticSearch);
router.post('/suggest-delegate', checkPlan('Premium'), suggestDelegate);
router.get('/revenue-forecast', checkPlan('Business'), getRevenueForecast);
router.get('/daily-briefing', getDailyBriefing);
router.get('/workload-analysis', checkPlan('Premium'), getWorkloadAnalysis);
router.get('/smart-schedule', getSmartSchedule);
router.get('/growth-plan', getGrowthPlan);

module.exports = router;
