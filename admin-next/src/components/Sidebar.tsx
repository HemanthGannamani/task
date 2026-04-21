'use client';

import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useAuthStore } from '@/store/authStore';
import { 
  LayoutDashboard, 
  Users, 
  Building2, 
  FileBox, 
  Settings, 
  CreditCard, 
  LogOut,
  Bell,
  ShieldCheck
} from 'lucide-react';
import { cn } from '@/lib/utils'; // I'll create this lib util next

const Sidebar = () => {
  const pathname = usePathname();
  const { user, clearAuth } = useAuthStore();
  
  const allMenuItems = [
    { icon: LayoutDashboard, label: 'Dashboard', path: '/dashboard', roles: ['admin', 'super_admin'] },
    { icon: Users, label: 'Team', path: '/team', roles: ['admin', 'super_admin'] },
    { icon: Building2, label: 'Organizations', path: '/organizations', roles: ['super_admin'] },
    { icon: FileBox, label: 'Reports', path: '/reports', roles: ['admin', 'super_admin'] },
    { icon: ShieldCheck, label: 'Security & Audit', path: '/audit', roles: ['super_admin'] },
    { icon: CreditCard, label: 'Subscriptions', path: '/subscriptions', roles: ['super_admin'] },
    { icon: Bell, label: 'Notifications', path: '/notifications', roles: ['admin', 'super_admin'] },
    { icon: Settings, label: 'Settings', path: '/settings', roles: ['admin', 'super_admin'] },
  ];

  const menuItems = allMenuItems.filter(item => 
    item.roles.includes(user?.role || '')
  );

  return (
    <div className="w-64 h-screen bg-slate-900 text-slate-300 flex flex-col border-r border-white/5 shadow-2xl z-20">
      <div className="p-6 flex items-center gap-3">
        <div className="w-9 h-9 bg-green-600 rounded-xl flex items-center justify-center shadow-lg shadow-green-600/20">
          <span className="text-white font-bold text-xl">A</span>
        </div>
        <span className="text-xl font-bold text-white tracking-tight">Antigravity</span>
      </div>

      <nav className="flex-1 px-4 py-4 space-y-1">
        {menuItems.map((item) => {
          const isActive = pathname === item.path;
          return (
            <Link
              key={item.path}
              href={item.path}
              className={cn(
                "flex items-center gap-3 px-3 py-2.5 rounded-xl transition-all duration-300",
                isActive 
                  ? 'bg-green-600/20 text-green-400 border border-green-600/30 shadow-[0_0_20px_rgba(34,197,94,0.1)]' 
                  : 'hover:bg-white/5 hover:text-white'
              )}
            >
              <item.icon size={20} />
              <span className="font-medium">{item.label}</span>
            </Link>
          );
        })}
      </nav>

      <div className="p-4 border-t border-white/5 bg-black/20">
        <div className="mb-4 px-3 py-2 bg-white/5 rounded-lg">
          <p className="text-xs text-slate-500 uppercase tracking-wider font-bold">Acting as</p>
          <p className="text-sm font-medium text-white truncate">{user?.name || 'Admin User'}</p>
        </div>
        <button 
          onClick={clearAuth}
          className="flex items-center gap-3 px-3 py-2.5 w-full rounded-xl hover:bg-red-500/10 hover:text-red-400 transition-all text-slate-400 group"
        >
          <LogOut size={20} className="group-hover:translate-x-1 transition-transform" />
          <span className="font-medium">Logout</span>
        </button>
      </div>
    </div>
  );
};

export default Sidebar;
