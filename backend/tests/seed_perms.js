const { Role, Permission, RolePermission } = require('./models');

async function seedPerms() {
    try {
        console.log('🌱 Seeding Permissions...');
        
        const perms = [
            'USER_MANAGE', 'TASK_CREATE', 'TASK_VIEW_ALL', 'ATTENDANCE_VIEW_ALL', 
            'REPORT_VIEW_ALL', 'ORG_MANAGE', 'ALL'
        ];

        for (const p of perms) {
            await Permission.findOrCreate({ where: { name: p }, defaults: { description: `Permission for ${p}` } });
        }

        const adminRole = await Role.findOne({ where: { name: 'ENTERPRISE_ADMIN' } });
        const managerRole = await Role.findOne({ where: { name: 'MANAGER' } });
        
        const allPerms = await Permission.findAll();
        
        if (adminRole) {
            await adminRole.setPermissions(allPerms);
            console.log('✅ Admin Permissions Set');
        }

        if (managerRole) {
            const managerPerms = allPerms.filter(p => !['ORG_MANAGE', 'ALL'].includes(p.name));
            await managerRole.setPermissions(managerPerms);
            console.log('✅ Manager Permissions Set');
        }

        console.log('🏁 Seeding Finished.');
        process.exit(0);
    } catch (e) {
        console.error('❌ Seeding Failed:', e);
        process.exit(1);
    }
}

seedPerms();
