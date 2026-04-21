const { Attendance, User, Workspace, Organization } = require('../models');
const moment = require('moment');

// Helper to calculate distance in meters
function getDistance(lat1, lon1, lat2, lon2) {
  const R = 6371e3; // Earth radius in meters
  const φ1 = lat1 * Math.PI / 180;
  const φ2 = lat2 * Math.PI / 180;
  const Δφ = (lat2 - lat1) * Math.PI / 180;
  const Δλ = (lon2 - lon1) * Math.PI / 180;

  const a = Math.sin(Δφ / 2) * Math.sin(Δφ / 2) +
            Math.cos(φ1) * Math.cos(φ2) *
            Math.sin(Δλ / 2) * Math.sin(Δλ / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

  return R * c;
}

// @desc    Record login (punch in)
// @route   POST /api/attendance/punch-in
// @access  Private
exports.punchIn = async (req, res) => {
  try {
    const date = moment().format('YYYY-MM-DD');

    // Check if already punched in
    let attendance = await Attendance.findOne({
      where: {
        userId: req.user.id,
        date
      }
    });

    if (attendance && attendance.loginTime) {
      return res.status(400).json({ success: false, message: 'Already punched in for today' });
    }

    if (!attendance) {
      const { latitude, longitude } = req.body;
      
      attendance = await Attendance.create({
        userId: req.user.id,
        date,
        loginTime: new Date(),
        latitude,
        longitude,
        status: moment().hour() >= 10 ? 'Late' : 'Present' 
      });

      // Update User Streak
      let userRecord = await User.findByPk(req.user.id);
      const lastPunch = await Attendance.findOne({
        where: { userId: userRecord.id },
        order: [['date', 'DESC']],
        offset: 1 // Yesterday
      });

      const today = moment().startOf('day');
      const yesterday = moment().subtract(1, 'days').startOf('day');

      if (lastPunch && moment(lastPunch.date).isSame(yesterday)) {
        userRecord.current_streak += 1;
      } else {
        userRecord.current_streak = 1;
      }
      
      // Award points for showing up
      const points = attendance.status === 'Late' ? 5 : 10;
      userRecord.total_points += points;
      
      await userRecord.save();
    }

    res.status(201).json({
      success: true,
      data: attendance
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Record logout (punch out)
// @route   POST /api/attendance/punch-out
// @access  Private
exports.punchOut = async (req, res) => {
  try {
    const date = moment().format('YYYY-MM-DD');

    const attendance = await Attendance.findOne({
      where: {
        userId: req.user.id,
        date
      }
    });

    if (!attendance || !attendance.loginTime) {
      return res.status(400).json({ success: false, message: 'You must punch in first' });
    }

    if (attendance.logoutTime) {
      return res.status(400).json({ success: false, message: 'Already punched out for today' });
    }

    const logoutTime = new Date();
    const duration = moment.duration(moment(logoutTime).diff(moment(attendance.loginTime)));
    const totalHours = duration.asHours().toFixed(2);

    await attendance.update({
      logoutTime,
      totalHours: parseFloat(totalHours)
    });

    res.status(200).json({
      success: true,
      data: attendance
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};

// @desc    Get today's attendance status
// @route   GET /api/attendance/today
// @access  Private
exports.getTodayAttendance = async (req, res) => {
  try {
    const date = moment().format('YYYY-MM-DD');
    const attendance = await Attendance.findOne({
      where: {
        userId: req.user.id,
        date
      }
    });

    res.status(200).json({
      success: true,
      data: attendance
    });
  } catch (error) {
    res.status(400).json({
      success: false,
      message: error.message
    });
  }
};
