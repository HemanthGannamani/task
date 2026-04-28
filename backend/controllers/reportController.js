const { Report, TimeLog, Task, User } = require('../models');
const { Op } = require('sequelize');
const moment = require('moment');

// @desc    Get work summary for the day
// @route   GET /api/reports/today
// @access  Private
exports.getTodaySummary = async (req, res) => {
  try {
    const todayStart = moment().startOf('day').toDate();
    const todayEnd = moment().endOf('day').toDate();

    const logs = await TimeLog.findAll({
      where: {
        userId: req.user.id,
        startTime: {
          [Op.between]: [todayStart, todayEnd]
        }
      },
      include: [{ model: Task, attributes: ['id', 'title'] }]
    });

    let totalDuration = 0;
    const taskSet = new Set();
    const taskList = [];

    logs.forEach(log => {
      totalDuration += log.duration;
      if (!taskSet.has(log.taskId)) {
        taskSet.add(log.taskId);
        taskList.push({ id: log.taskId, title: log.Task.title });
      }
    });

    res.status(200).json({
      success: true,
      data: {
        totalHours: (totalDuration / 60).toFixed(2),
        tasksWorked: taskList,
        logsCount: logs.length
      }
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Submit daily report
// @route   POST /api/reports
// @access  Private
exports.submitReport = async (req, res) => {
  try {
    const { totalHours, tasksWorked, notes, issues } = req.body;
    const date = moment().format('YYYY-MM-DD');

    // Check if report already exists for today
    let report = await Report.findOne({
      where: {
        userId: req.user.id,
        date
      }
    });

    if (report) {
      // Update existing
      report = await report.update({
        totalHours,
        tasksWorked,
        notes,
        issues,
        isSubmitted: true
      });
    } else {
      // Create new
      report = await Report.create({
        userId: req.user.id,
        date,
        totalHours,
        tasksWorked,
        notes,
        issues,
        isSubmitted: true,
        attachments: req.file ? `/uploads/${req.file.filename}` : null
      });
    }

    // Update Streak and Points (Automated Engagement)
    const userToUpdate = await User.findByPk(req.user.id);
    if (userToUpdate) {
      userToUpdate.currentStreak += 1;
      userToUpdate.totalPoints += 50; // Bonus for submitting report
      await userToUpdate.save();
    }

    res.status(201).json({
      success: true,
      data: report
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Get all reports for user
// @route   GET /api/reports
// @access  Private
exports.getReports = async (req, res) => {
  try {
    const reports = await Report.findAll({
      where: { userId: req.user.id },
      order: [['date', 'DESC']]
    });
    res.status(200).json({
      success: true,
      data: reports
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Get today's report
// @route   GET /api/reports/today
// @access  Private
exports.getTodayReport = async (req, res) => {
  try {
    const report = await Report.findOne({
      where: {
        userId: req.user.id,
        date: moment().format('YYYY-MM-DD')
      }
    });

    if (!report) {
      return res.status(404).json({ success: false, message: 'No report for today yet' });
    }

    res.status(200).json({
      success: true,
      data: report
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

const ExcelJS = require('exceljs');

// @desc    Download team report as Excel/CSV
// @route   GET /api/reports/download
// @access  Private (Manager/Admin)
exports.downloadReport = async (req, res) => {
  try {
    const { startDate, endDate } = req.query;
    
    // Fetch all reports for the organization
    const { User, Report } = require('../models');
    const reports = await Report.findAll({
      include: [{ 
        model: User, 
        where: { organizationId: req.user.organizationId },
        attributes: ['name', 'phone']
      }],
      where: {
        date: {
          [Op.between]: [
            startDate || moment().startOf('month').format('YYYY-MM-DD'),
            endDate || moment().format('YYYY-MM-DD')
          ]
        }
      },
      order: [['date', 'DESC']]
    });

    const workbook = new ExcelJS.Workbook();
    const worksheet = workbook.addWorksheet('Attendance & Tasks');

    worksheet.columns = [
      { header: 'Date', key: 'date', width: 15 },
      { header: 'Employee', key: 'name', width: 25 },
      { header: 'Hours', key: 'hours', width: 10 },
      { header: 'Status', key: 'status', width: 15 },
      { header: 'Tasks Summary', key: 'tasks', width: 50 },
      { header: 'Issues', key: 'issues', width: 30 },
    ];

    reports.forEach(report => {
      worksheet.addRow({
        date: report.date,
        name: report.User.name,
        hours: report.totalHours,
        status: report.isSubmitted ? 'Submitted' : 'Pending',
        tasks: report.tasksWorked,
        issues: report.issues || 'None'
      });
    });

    res.setHeader('Content-Type', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet');
    res.setHeader('Content-Disposition', `attachment; filename=team_report_${moment().format('YYYY-MM-DD')}.xlsx`);

    await workbook.xlsx.write(res);
    res.end();
  } catch (error) {
    res.status(400).json({ success: false, message: error.message });
  }
};

// @desc    Get all reports for the team
// @route   GET /api/reports/team
// @access  Private (Manager/Admin)
exports.getTeamReports = async (req, res) => {
  try {
    const { User, Report } = require('../models');
    const reports = await Report.findAll({
      include: [{ 
        model: User, 
        where: { organizationId: req.user.organizationId },
        attributes: ['id', 'name', 'phone']
      }],
      order: [['date', 'DESC'], ['createdAt', 'DESC']]
    });

    res.status(200).json({
      success: true,
      data: reports
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};
