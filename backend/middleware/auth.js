const jwt = require('jsonwebtoken');
const { User, Role, Permission } = require('../models');

const protect = async (req, res, next) => {
  let token;

  if (
    req.headers.authorization &&
    req.headers.authorization.startsWith('Bearer')
  ) {
    try {
      // Get token from header
      token = req.headers.authorization.split(' ')[1];

      // Verify token
      const decoded = jwt.verify(token, process.env.JWT_SECRET);

      // Get user with Role and Permissions
      req.user = await User.findByPk(decoded.id, {
        include: [
          {
            model: Role,
            as: 'userRole',
            include: [{ model: Permission, through: { attributes: [] } }]
          }
        ]
      });

      if (!req.user) {
        return res.status(401).json({ message: 'User not found' });
      }

      // Populate user permissions for easy access
      const permissionsList = req.user.userRole ? 
                             (req.user.userRole.Permissions || req.user.userRole.permissions || []) : 
                             [];
      req.user.permissions = permissionsList.map(p => p.name);
      
      // Inject organization_id into all requests for tenant isolation
      req.organizationId = req.user.organizationId;

      next();
    } catch (error) {
      console.error(error);
      res.status(401).json({ message: 'Not authorized, token failed' });
    }
  }

  if (!token) {
    res.status(401).json({ message: 'Not authorized, no token' });
  }
};

// Check for granular permissions
const checkPermission = (permissionName) => {
  return (req, res, next) => {
    if (!req.user.permissions.includes(permissionName) && !req.user.permissions.includes('ALL')) {
      return res.status(403).json({
        message: `User does not have permission: ${permissionName}`
      });
    }
    next();
  };
};

// Check if user's role is in the allowed roles list
const authorize = (...roles) => {
  return (req, res, next) => {
    if (!req.user) {
      return res.status(401).json({ message: 'Not authorized' });
    }

    // Support role stored directly on user OR via the associated userRole relation
    const rawRole =
      req.user.role ||
      (req.user.userRole && req.user.userRole.name) ||
      '';
      
    // Normalize string to match generic lowercase roles like 'admin'
    const userRole = rawRole.toLowerCase();
    let normalizedRole = 'employee';
    if (userRole.includes('super')) normalizedRole = 'super_admin';
    else if (userRole.includes('admin')) normalizedRole = 'admin';
    else if (userRole.includes('manager')) normalizedRole = 'manager';

    if (!roles.includes(normalizedRole) && !roles.includes(rawRole)) {
      return res.status(403).json({
        message: `Role '${rawRole}' is not authorized to access this route`
      });
    }

    next();
  };
};

const checkPlan = (requiredPlan) => {
  return (req, res, next) => {
    const plans = ['Free', 'Premium', 'Business'];
    const userPlan = req.user.subscriptionPlan || 'Free';
    
    if (plans.indexOf(userPlan) < plans.indexOf(requiredPlan)) {
      return res.status(403).json({
        success: false,
        message: `This feature requires a ${requiredPlan} subscription.`
      });
    }
    next();
  };
};

module.exports = { protect, checkPermission, authorize, checkPlan };
