'use client';

import React, { useState } from 'react';
import { useRouter } from 'next/navigation';
import { useAuthStore } from '@/store/authStore';
import { authService } from '@/services/api';
import { Smartphone, Shield, Lock, AlertCircle } from 'lucide-react';
import { motion } from 'framer-motion';

export default function LoginPage() {
  const router = useRouter();
  const setAuth = useAuthStore((state) => state.setAuth);
  
  const [phone, setPhone] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleLogin = async (e?: React.FormEvent, bypassPhone?: string) => {
    if (e) e.preventDefault();
    
    const targetPhone = bypassPhone || phone;
    
    if (!targetPhone) {
      setError('Please enter a phone number');
      return;
    }

    setLoading(true);
    setError('');

    try {
      const response = await authService.login(targetPhone);
      const { data: user, token } = response.data;
      
      // Use token for both access and refresh if second token isn't provided by backend yet
      setAuth(user, token, token); 
      router.push('/dashboard');
    } catch (err: any) {
      setError(err.response?.data?.message || 'Login failed. Check server connection.');
    } finally {
      setLoading(false);
    }
  };

  const handleBypass = () => {
    setPhone('+919999999999');
    handleLogin(undefined, '+919999999999');
  };

  return (
    <div className="min-h-screen bg-zinc-950 flex items-center justify-center p-4 selection:bg-primary-500/30">
      {/* Background Decorative Elements */}
      <div className="absolute inset-0 overflow-hidden pointer-events-none">
        <div className="absolute -top-[10%] -left-[10%] w-[40%] h-[40%] bg-primary-900/20 blur-[120px] rounded-full" />
        <div className="absolute -bottom-[10%] -right-[10%] w-[40%] h-[40%] bg-blue-900/20 blur-[120px] rounded-full" />
      </div>

      <motion.div 
        initial={{ opacity: 0, y: 20 }}
        animate={{ opacity: 1, y: 0 }}
        className="w-full max-w-md relative z-10"
      >
        <div className="bg-zinc-900/50 backdrop-blur-xl border border-zinc-800 rounded-3xl p-8 shadow-2xl">
          <div className="flex flex-col items-center mb-10">
            <div className="w-16 h-16 bg-primary-500/10 rounded-2xl flex items-center justify-center text-primary-500 mb-6 border border-primary-500/20 shadow-inner">
              <Shield size={32} />
            </div>
            <h1 className="text-2xl font-bold text-white tracking-tight mb-2 text-center">
              Admin Next Console
            </h1>
            <p className="text-zinc-400 text-sm text-center">
              Access the next-generation management dashboard
            </p>
          </div>

          {error && (
            <motion.div 
              initial={{ opacity: 0, scale: 0.95 }}
              animate={{ opacity: 1, scale: 1 }}
              className="mb-6 p-4 bg-red-500/10 border border-red-500/20 rounded-2xl flex items-start gap-3 text-red-400 text-sm"
            >
              <AlertCircle size={18} className="shrink-0 mt-0.5" />
              <p>{error}</p>
            </motion.div>
          )}

          <form onSubmit={handleLogin} className="space-y-6">
            <div className="space-y-2">
              <label className="text-xs font-bold text-zinc-500 uppercase tracking-widest ml-1">
                Phone Number
              </label>
              <div className="relative group">
                <Smartphone className="absolute left-4 top-1/2 -translate-y-1/2 text-zinc-500 group-focus-within:text-primary-500 transition-colors" size={20} />
                <input 
                  type="tel"
                  placeholder="+91 99999 99999"
                  className="w-full bg-zinc-800/50 border border-zinc-700/50 rounded-2xl py-4 pl-12 pr-4 text-white focus:ring-2 focus:ring-primary-500/50 focus:border-primary-500 outline-none transition-all placeholder:text-zinc-600"
                  value={phone}
                  onChange={(e) => setPhone(e.target.value)}
                />
              </div>
            </div>

            <div className="p-4 bg-primary-500/5 border border-primary-500/10 rounded-2xl">
              <div className="flex items-start gap-3">
                <div className="mt-1">
                  <div className="w-2 h-2 bg-primary-500 rounded-full animate-pulse" />
                </div>
                <p className="text-xs text-zinc-400 leading-relaxed">
                  <span className="text-primary-400 font-semibold uppercase tracking-tighter mr-1">Dev Mode:</span> 
                  SMS verification is bypassed for Super Admin. Use the shortcut below for quick access.
                </p>
              </div>
            </div>

            <button 
              type="submit"
              disabled={loading}
              className="w-full bg-white text-zinc-950 font-bold py-4 rounded-2xl transition-all hover:bg-zinc-200 active:scale-[0.98] disabled:opacity-50 disabled:pointer-events-none flex items-center justify-center gap-2 shadow-xl shadow-white/5"
            >
              {loading ? (
                <div className="w-5 h-5 border-2 border-zinc-900/30 border-t-zinc-900 rounded-full animate-spin" />
              ) : (
                <>
                  <span>Sign In</span>
                  <Lock size={18} />
                </>
              )}
            </button>

            <button 
              type="button"
              onClick={handleBypass}
              disabled={loading}
              className="w-full bg-primary-600/10 hover:bg-primary-600/20 text-primary-400 font-semibold py-3 rounded-2xl border border-primary-600/20 transition-all text-sm"
            >
              🚀 DEVELOPER BYPASS (+919999999999)
            </button>
          </form>

          <div className="mt-10 text-center">
            <p className="text-[10px] text-zinc-600 font-bold uppercase tracking-[0.2em]">
              Antigravity Enterprise Auth v2.0
            </p>
          </div>
        </div>
      </motion.div>
    </div>
  );
}
