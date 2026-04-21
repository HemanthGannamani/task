import UserTable from '@/components/UserTable';
import { Plus, Download, Filter } from 'lucide-react';

export default function TeamPage() {
  // Mock data - will be replaced with React Query fetch
  const mockUsers = [
    { id: '1', name: 'John Doe', email: 'john@example.com', phone: '+91 9876543210', role: 'SUPER_ADMIN', isActive: true },
    { id: '2', name: 'Alice Smith', email: 'alice@company.com', phone: '+91 8888888888', role: 'MANAGER', isActive: true },
    { id: '3', name: 'Bob Wilson', email: 'bob@work.com', phone: '+91 7777777777', role: 'EMPLOYEE', isActive: false },
  ];

  return (
    <div className="space-y-8 animate-in slide-in-from-bottom-4 duration-700">
      <div className="flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-bold text-slate-900 tracking-tight">Team Management</h1>
          <p className="text-slate-500 mt-1">Control access levels and monitor activity for all users.</p>
        </div>
        
        <div className="flex items-center gap-3">
          <button className="flex items-center gap-2 px-4 py-2 text-sm font-bold text-slate-600 bg-white border border-slate-200 rounded-xl hover:bg-slate-50 transition-all">
            <Download size={18} />
            Export
          </button>
          <button className="flex items-center gap-2 px-4 py-2 text-sm font-bold text-white bg-green-600 rounded-xl hover:bg-green-700 shadow-lg shadow-green-600/20 transition-all">
            <Plus size={18} />
            Add Member
          </button>
        </div>
      </div>

      <div className="flex items-center gap-4 bg-white p-4 rounded-xl border border-slate-200">
        <div className="flex-1 relative">
          <Filter className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" size={18} />
          <input 
            type="text" 
            placeholder="Search by name, email, or role..." 
            className="w-full pl-10 pr-4 py-2 bg-slate-50 border-none rounded-lg text-sm focus:ring-2 focus:ring-green-500/20 transition-all"
          />
        </div>
        <select className="bg-slate-50 border-none rounded-lg text-sm font-medium px-4 py-2 focus:ring-2 focus:ring-green-500/20 outline-none">
          <option>All Roles</option>
          <option>Super Admin</option>
          <option>Manager</option>
          <option>Employee</option>
        </select>
      </div>

      <UserTable users={mockUsers} />
    </div>
  );
}
