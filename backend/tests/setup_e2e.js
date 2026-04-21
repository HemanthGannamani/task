const { sequelize, User, Organization, Role, Permission, RolePermission, Task } = require('./models');

async function setup() {
    try {
        console.log('🧹 Cleaning Database...');
        if (sequelize.options.dialect === 'sqlite') {
            await sequelize.query('PRAGMA foreign_keys = OFF;');
        }
        await sequelize.sync({ force: true });
        if (sequelize.options.dialect === 'sqlite') {
            await sequelize.query('PRAGMA foreign_keys = ON;');
        }
        
        console.log('🌱 Seeding Roles & Permissions...');
        const perms = [
            { name: 'USER_MANAGE' }, { name: 'TASK_CREATE' }, { name: 'TASK_VIEW_ALL' },
            { name: 'ATTENDANCE_VIEW_ALL' }, { name: 'REPORT_VIEW_ALL' }, { name: 'ALL' }
        ];
        const createdPerms = await Permission.bulkCreate(perms);

        const adminRole = await Role.create({ name: 'ENTERPRISE_ADMIN', isSystemRole: true });
        const managerRole = await Role.create({ name: 'MANAGER', isSystemRole: true });
        const employeeRole = await Role.create({ name: 'EMPLOYEE', isSystemRole: true });

        await adminRole.setPermissions(createdPerms);
        await managerRole.setPermissions(createdPerms.filter(p => p.name !== 'ALL'));

        console.log('🏢 Creating Organization...');
        const org = await Organization.create({ name: 'Test Corp', slug: 'test-corp' });

        console.log('👥 Creating Test Users...');
        await User.create({ name: 'Test Admin', phone: '+910000000000', roleId: adminRole.id, organizationId: org.id });
        await User.create({ name: 'Test Manager', phone: '+911111111111', roleId: managerRole.id, organizationId: org.id });
        const emp = await User.create({ name: 'Test Employee', phone: '+912222222222', roleId: employeeRole.id, organizationId: org.id });

        console.log('📋 Adding a Task for the employee...');
        await Task.create({
            title: 'Initial Task',
            description: 'Test task for E2E',
            assignedTo: emp.id,
            organizationId: org.id,
            createdBy: emp.id // Self assigned for test
        });

        console.log('🏁 Setup Finished. Ready for E2E.');
        process.exit(0);
    } catch (e) {
        console.error('❌ Setup Failed:', e);
        process.exit(1);
    }
}

setup();
