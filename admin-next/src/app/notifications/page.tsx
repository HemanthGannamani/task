'use client';

import { useState, useEffect } from 'react';
import { Bell, Send, Users, ShieldAlert, History, Info } from 'lucide-react';
import api from '@/services/api';

export default function NotificationsPage() {
  const [title, setTitle] = useState('');
  const [body, setBody] = useState('');
  const [topic, setTopic] = useState('all'); // all, managers, employees
  const [isSending, setIsSending] = useState(false);
  const [message, setMessage] = useState<{ type: 'success' | 'error', text: string } | null>(null);

  const handleSend = async (e: React.FormEvent) => {
    e.preventDefault();
    setIsSending(true);
    setMessage(null);

    try {
      // Assuming we have an endpoint for this
      const response = await api.post('/admin/notifications/send', {
        title,
        body,
        topic,
      });

      if (response.data.success) {
        setMessage({ type: 'success', text: 'Notification sent successfully!' });
        setTitle('');
        setBody('');
      } else {
        setMessage({ type: 'error', text: response.data.message || 'Failed to send notification' });
      }
    } catch (err: any) {
      setMessage({ type: 'error', text: err.response?.data?.message || 'An error occurred while sending' });
    } finally {
      setIsSending(false);
    }
  };

  return (
    <div className="max-w-4xl mx-auto space-y-8">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-slate-900 tracking-tight">Push Notifications</h1>
          <p className="text-slate-500 mt-1 text-lg">Broadcast messages to your mobile workforce in real-time.</p>
        </div>
        <div className="h-14 w-14 bg-green-100 rounded-2xl flex items-center justify-center">
          <Bell className="text-green-600" size={28} />
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-3 gap-8">
        <div className="md:col-span-2">
          <div className="bg-white rounded-3xl border border-slate-200 shadow-xl shadow-slate-200/40 overflow-hidden">
            <div className="p-8 border-b border-slate-100 bg-slate-50/50">
              <h2 className="text-xl font-semibold text-slate-800 flex items-center gap-2">
                <Send size={20} className="text-green-500" />
                Compose Broadcast
              </h2>
            </div>
            
            <form onSubmit={handleSend} className="p-8 space-y-6">
              <div className="space-y-2">
                <label className="text-sm font-bold text-slate-700 uppercase tracking-wider">Target Audience</label>
                <div className="grid grid-cols-3 gap-4">
                  {['all', 'managers', 'employees'].map((t) => (
                    <button
                      key={t}
                      type="button"
                      onClick={() => setTopic(t)}
                      className={`py-3 px-4 rounded-xl border-2 transition-all font-medium capitalize ${
                        topic === t 
                          ? 'border-green-500 bg-green-50 text-green-700 ring-4 ring-green-500/10' 
                          : 'border-slate-100 bg-white text-slate-500 hover:border-slate-200'
                      }`}
                    >
                      {t}
                    </button>
                  ))}
                </div>
              </div>

              <div className="space-y-2">
                <label htmlFor="title" className="text-sm font-bold text-slate-700 uppercase tracking-wider">Title</label>
                <input
                  id="title"
                  type="text"
                  value={title}
                  onChange={(e) => setTitle(e.target.value)}
                  placeholder="e.g. New Task Assigned"
                  className="w-full px-5 py-4 rounded-xl border border-slate-200 focus:outline-none focus:ring-4 focus:ring-green-500/10 focus:border-green-500 transition-all text-lg"
                  required
                />
              </div>

              <div className="space-y-2">
                <label htmlFor="body" className="text-sm font-bold text-slate-700 uppercase tracking-wider">Message Body</label>
                <textarea
                  id="body"
                  value={body}
                  onChange={(e) => setBody(e.target.value)}
                  placeholder="Type your message here..."
                  rows={4}
                  className="w-full px-5 py-4 rounded-xl border border-slate-200 focus:outline-none focus:ring-4 focus:ring-green-500/10 focus:border-green-500 transition-all text-lg"
                  required
                />
              </div>

              {message && (
                <div className={`p-4 rounded-xl flex items-center gap-3 ${
                  message.type === 'success' ? 'bg-green-100 text-green-700' : 'bg-red-100 text-red-700'
                }`}>
                  {message.type === 'success' ? <ShieldAlert size={20} /> : <Info size={20} />}
                  <p className="font-medium">{message.text}</p>
                </div>
              )}

              <button
                type="submit"
                disabled={isSending}
                className="w-full bg-slate-900 text-white py-5 rounded-2xl font-bold text-lg hover:bg-slate-800 transition-all flex items-center justify-center gap-3 disabled:opacity-50 disabled:cursor-not-allowed shadow-xl shadow-slate-900/20"
              >
                {isSending ? 'Broadcasting...' : (
                  <>
                    <Send size={22} />
                    Send Notification
                  </>
                )}
              </button>
            </form>
          </div>
        </div>

        <div className="space-y-8">
          <div className="bg-slate-900 rounded-3xl p-8 text-white shadow-2xl relative overflow-hidden group">
            <div className="absolute -right-8 -top-8 w-32 h-32 bg-green-500/20 rounded-full blur-3xl group-hover:bg-green-500/40 transition-all duration-700"></div>
            <h3 className="text-xl font-bold mb-4 relative z-10">Broadcast Stats</h3>
            <div className="space-y-4 relative z-10">
              <div className="flex items-center justify-between p-4 bg-white/5 rounded-2xl">
                <span className="text-slate-400">Total Tokens</span>
                <span className="text-2xl font-bold">1.2k</span>
              </div>
              <div className="flex items-center justify-between p-4 bg-white/5 rounded-2xl">
                <span className="text-slate-400">Active Today</span>
                <span className="text-2xl font-bold">842</span>
              </div>
            </div>
          </div>

          <div className="bg-white rounded-3xl border border-slate-200 p-8 shadow-xl shadow-slate-200/40">
            <h3 className="text-xl font-bold text-slate-800 mb-6 flex items-center gap-2">
              <History size={20} className="text-slate-400" />
              Recent Alerts
            </h3>
            <div className="space-y-6">
              {[1, 2].map((i) => (
                <div key={i} className="flex gap-4">
                  <div className="h-10 w-10 bg-slate-50 rounded-xl flex items-center justify-center flex-shrink-0">
                    <Bell size={18} className="text-slate-400" />
                  </div>
                  <div>
                    <p className="font-bold text-slate-800">System Maintenance</p>
                    <p className="text-sm text-slate-500 line-clamp-1">The system will be down for 2 hours...</p>
                    <p className="text-xs text-slate-400 mt-1">2 hours ago</p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
