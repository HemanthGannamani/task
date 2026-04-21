'use client';

import { useState, useEffect } from 'react';
import api from '@/services/api';
import { QRCodeSVG } from 'qrcode.react';
import { 
  ShieldCheck, 
  Download, 
  Copy, 
  Check, 
  ChevronRight,
  ShieldAlert,
  Save
} from 'lucide-react';

export default function MfaSetupPage() {
  const [step, setStep] = useState(1);
  const [setupData, setSetupData] = useState<any>(null);
  const [otp, setOtp] = useState('');
  const [copied, setCopied] = useState(false);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleStartSetup = async () => {
    setLoading(true);
    try {
      const response = await api.post('/admin/setup-mfa');
      setSetupData(response.data.data);
      setStep(2);
    } catch (err) {
      setError('Failed to initialize MFA setup.');
    } finally {
      setLoading(false);
    }
  };

  const handleFinalize = async () => {
    setLoading(true);
    setError('');
    try {
      await api.post('/admin/finalize-mfa', {
        secret: setupData.secret,
        otp: otp,
        backupCodes: setupData.backupCodes
      });
      setStep(3);
    } catch (err) {
      setError('Invalid code. Please try again.');
    } finally {
      setLoading(false);
    }
  };

  const copyCodes = () => {
    navigator.clipboard.writeText(setupData.backupCodes.join('\n'));
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  };

  return (
    <div className="max-w-4xl mx-auto space-y-8 animate-in fade-in slide-in-from-bottom-4 duration-700">
      <div>
        <h1 className="text-2xl font-bold text-slate-900 flex items-center gap-3 tracking-tight">
          <ShieldCheck className="text-green-600" />
          Multi-Factor Authentication
        </h1>
        <p className="text-slate-500 mt-1">Enhance your account security by enabling TOTP-based authentication.</p>
      </div>

      {step === 1 && (
        <div className="bg-white p-8 rounded-2xl border border-slate-200 text-center space-y-6 shadow-sm">
          <div className="w-16 h-16 bg-green-50 rounded-full flex items-center justify-center mx-auto text-green-600">
            <ShieldCheck size={32} />
          </div>
          <h3 className="text-xl font-bold text-slate-900">Secure your account</h3>
          <p className="text-slate-500 max-w-md mx-auto">
            MFA adds an extra layer of protection to your account by requiring a code from your mobile device when you log in.
          </p>
          <button 
            onClick={handleStartSetup}
            disabled={loading}
            className="px-8 py-3 bg-green-600 text-white font-bold rounded-xl hover:bg-green-700 transition-all shadow-lg shadow-green-600/20"
          >
            Enable MFA Now
          </button>
        </div>
      )}

      {step === 2 && setupData && (
        <div className="grid grid-cols-1 md:grid-cols-2 gap-8 h-full">
          <div className="bg-white p-8 rounded-2xl border border-slate-200 shadow-sm space-y-6">
            <h3 className="font-bold text-slate-900 flex items-center gap-2 italic underline decoration-green-600/30">
              1. Scan QR Code
            </h3>
            <p className="text-sm text-slate-500">Scan this code with Google Authenticator, Authy, or Microsoft Authenticator.</p>
            <div className="bg-slate-50 p-6 rounded-2xl flex items-center justify-center border border-slate-100">
              <QRCodeSVG value={setupData.otpauth} size={200} />
            </div>
            <div className="p-3 bg-slate-50 rounded-lg text-xs font-mono break-all text-slate-500">
              Secret: {setupData.secret}
            </div>
          </div>

          <div className="space-y-8">
            <div className="bg-white p-8 rounded-2xl border border-slate-200 shadow-sm space-y-6">
              <h3 className="font-bold text-slate-900 italic underline decoration-green-600/30">
                2. Backup Codes
              </h3>
              <p className="text-sm text-slate-500">Download these recovery codes. They allow access if you lose your phone.</p>
              <div className="grid grid-cols-2 gap-2 text-xs font-mono p-4 bg-slate-50 rounded-xl border border-slate-100">
                {setupData.backupCodes.map((code: string) => (
                  <span key={code}>{code}</span>
                ))}
              </div>
              <button 
                onClick={copyCodes}
                className="flex items-center gap-2 text-xs font-bold text-slate-600 hover:text-green-600 transition-colors"
              >
                {copied ? <Check size={14} className="text-green-600" /> : <Copy size={14} />}
                {copied ? 'Copied codes' : 'Copy recovery codes'}
              </button>
            </div>

            <div className="bg-white p-8 rounded-2xl border border-slate-200 shadow-sm space-y-6">
              <h3 className="font-bold text-slate-900 italic underline decoration-green-600/30">
                3. Verify Code
              </h3>
              <input 
                type="text" 
                maxLength={6}
                value={otp}
                onChange={(e) => setOtp(e.target.value)}
                placeholder="000000"
                className="w-full text-center text-3xl font-bold tracking-[10px] p-4 bg-slate-50 border border-slate-200 rounded-xl focus:ring-4 focus:ring-green-600/10 focus:border-green-600 outline-none transition-all"
              />
              {error && <p className="text-xs font-bold text-red-600 text-center">{error}</p>}
              <button 
                onClick={handleFinalize}
                disabled={loading || otp.length < 6}
                className="w-full py-4 bg-slate-900 text-white font-bold rounded-xl hover:bg-black transition-all disabled:opacity-50"
              >
                Finalize Enrollment
              </button>
            </div>
          </div>
        </div>
      )}

      {step === 3 && (
        <div className="bg-white p-12 rounded-3xl border border-slate-200 text-center space-y-8 shadow-xl animate-in zoom-in duration-500">
          <div className="w-20 h-20 bg-green-100 rounded-full flex items-center justify-center mx-auto text-green-600 shadow-inner">
            <ShieldCheck size={40} />
          </div>
          <div>
            <h3 className="text-3xl font-extrabold text-slate-900 tracking-tight">MFA Successfully Enabled</h3>
            <p className="text-slate-500 mt-3 max-w-sm mx-auto">
              Your account is now protected with military-grade multi-factor authentication.
            </p>
          </div>
          
          <div className="bg-orange-50 p-6 rounded-2xl border border-orange-100 flex items-start gap-4 text-left max-w-md mx-auto">
            <ShieldAlert className="text-orange-600 flex-shrink-0" size={24} />
            <div>
              <h4 className="font-bold text-orange-900 text-sm">One last thing...</h4>
              <p className="text-xs text-orange-700 mt-1">
                Ensure you have safely stored your recovery codes. If you lose your MFA device and don't have these codes, you will be locked out of the enterprise dashboard.
              </p>
            </div>
          </div>

          <button 
            onClick={() => window.location.href = '/dashboard'}
            className="px-10 py-4 bg-green-600 text-white font-bold rounded-2xl hover:bg-green-700 transition-all shadow-xl shadow-green-600/20"
          >
            Return to Dashboard
          </button>
        </div>
      )}
    </div>
  );
}
