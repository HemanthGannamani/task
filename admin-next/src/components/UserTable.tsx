'use client';

import React, { useState } from 'react';
import { MoreVertical, Mail, Phone, Shield, Power, Trash2, CheckCircle2, XCircle } from 'lucide-react';
import { cn } from '@/lib/utils';

interface User {
  id: string;
  name: string;
  email?: string;
  phone: string;
  role: string;
  isActive: boolean;
}

interface UserTableProps {
  users: User[];
  onRefresh?: () => void;
}

const UserTable: React.FC<UserTableProps> = ({ users, onRefresh }) => {
  const [activeMenu, setActiveMenu] = useState<string | null>(null);

  return (
    <div className="bg-white rounded-2xl border border-slate-200 shadow-sm overflow-hidden">
      <div className="overflow-x-auto">
        <table className="w-full text-left border-collapse">
          <thead>
            <tr className="border-b border-slate-100 bg-slate-50/50 text-xs text-slate-500 uppercase font-bold tracking-wider">
              <th className="px-6 py-4">Identity</th>
              <th className="px-6 py-4">Communication</th>
              <th className="px-6 py-4">Access Level</th>
              <th className="px-6 py-4">Status</th>
              <th className="px-6 py-4 text-right">Control</th>
            </tr>
          </thead>
          <tbody className="divide-y divide-slate-100">
            {users.map((user) => (
              <tr key={user.id} className="hover:bg-slate-50/80 transition-all duration-200 group">
                <td className="px-6 py-4">
                  <div className="flex items-center gap-4">
                    <div className="w-10 h-10 rounded-full bg-slate-100 text-slate-600 flex items-center justify-center font-bold border border-slate-200">
                      {user.name.charAt(0)}
                    </div>
                    <div>
                      <p className="font-bold text-slate-900 group-hover:text-green-600 transition-colors uppercase tracking-tight">{user.name}</p>
                      <p className="text-xs text-slate-400 font-mono mt-0.5">{user.id.substring(0, 8)}</p>
                    </div>
                  </div>
                </td>
                <td className="px-6 py-4">
                  <div className="space-y-1.5">
                    <div className="flex items-center gap-2 text-sm text-slate-600">
                      <Mail size={14} className="text-slate-400" /> {user.email || '—'}
                    </div>
                    <div className="flex items-center gap-2 text-sm text-slate-600">
                      <Phone size={14} className="text-slate-400" /> {user.phone}
                    </div>
                  </div>
                </td>
                <td className="px-6 py-4">
                  <div className="flex items-center gap-2.5">
                    <div className="p-1.5 bg-slate-100 rounded-lg text-slate-500 group-hover:bg-green-50 group-hover:text-green-600 transition-colors">
                      <Shield size={16} />
                    </div>
                    <span className="text-sm font-bold text-slate-700 uppercase tracking-wide">
                      {user.role}
                    </span>
                  </div>
                </td>
                <td className="px-6 py-4">
                  <span className={cn(
                    "inline-flex items-center gap-1.5 px-3 py-1 rounded-full text-xs font-bold transition-all",
                    user.isActive 
                      ? 'bg-green-50 text-green-700 border border-green-100' 
                      : 'bg-red-50 text-red-700 border border-red-100'
                  )}>
                    {user.isActive ? <CheckCircle2 size={12} /> : <XCircle size={12} />}
                    {user.isActive ? 'Active' : 'Disabled'}
                  </span>
                </td>
                <td className="px-6 py-4 text-right">
                  <button 
                    onClick={() => setActiveMenu(activeMenu === user.id ? null : user.id)}
                    className="p-2 hover:bg-slate-100 rounded-xl text-slate-400 hover:text-slate-600 transition-all border border-transparent hover:border-slate-200"
                  >
                    <MoreVertical size={18} />
                  </button>
                  {/* Dropdown implementation similar to before but more polished */}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
};

export default UserTable;
