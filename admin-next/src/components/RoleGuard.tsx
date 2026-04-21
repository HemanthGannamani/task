'use client';

import { useAuthStore } from '@/store/authStore';
import { useRouter } from 'next/navigation';
import { useEffect } from 'react';
import { ShieldAlert } from 'lucide-react';

interface RoleGuardProps {
  children: React.ReactNode;
  allowedRoles: string[];
}

/**
 * Enterprise Role Guard Component
 * Enforces RBAC at the component/page level in Next.js
 */
export default function RoleGuard({ children, allowedRoles }: RoleGuardProps) {
  const { user } = useAuthStore();
  const router = useRouter();

  const userRole = user?.role?.toUpperCase() || '';
  const hasAccess = allowedRoles.map(r => r.toUpperCase()).includes(userRole);

  if (!user) return null; // Wait for hydration or redirect handled by middleware

  if (!hasAccess) {
    return (
      <div className="flex flex-col items-center justify-center min-h-[60vh] p-8 text-center animate-in fade-in duration-500">
        <div className="p-4 bg-red-50 rounded-2xl border border-red-100 mb-6">
          <ShieldAlert className="h-12 w-12 text-red-600" />
        </div>
        <h2 className="text-2xl font-bold text-slate-900 tracking-tight">Access Denied</h2>
        <p className="text-slate-500 mt-2 max-w-sm">
          You do not have the necessary permissions to view this resource. 
          Please contact your system administrator.
        </p>
      </div>
    );
  }

  return <>{children}</>;
}
