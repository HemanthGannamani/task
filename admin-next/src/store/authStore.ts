import { create } from 'zustand';
import { persist } from 'zustand/middleware';

interface User {
  id: string;
  name: string;
  email: string;
  role: string;
}

interface AuthState {
  user: User | null;
  accessToken: string | null;
  refreshToken: string | null;
  mfaRequired: boolean;
  mfaToken: string | null;
  setAuth: (user: User, access: string, refresh: string) => void;
  setMfaRequired: (token: string) => void;
  clearAuth: () => void;
}

export const useAuthStore = create<AuthState>()(
  persist(
    (set) => ({
      user: null,
      accessToken: null,
      refreshToken: null,
      mfaRequired: false,
      mfaToken: null,
      setAuth: (user, access, refresh) => set({ 
        user, 
        accessToken: access, 
        refreshToken: refresh, 
        mfaRequired: false, 
        mfaToken: null 
      }),
      setMfaRequired: (token) => set({ 
        mfaRequired: true, 
        mfaToken: token 
      }),
      clearAuth: () => set({ 
        user: null, 
        accessToken: null, 
        refreshToken: null, 
        mfaRequired: false, 
        mfaToken: null 
      }),
    }),
    {
      name: 'auth-storage',
    }
  )
);
