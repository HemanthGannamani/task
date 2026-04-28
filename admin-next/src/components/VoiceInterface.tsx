'use client';

import React, { useState, useEffect, useCallback } from 'react';
import { useRouter } from 'next/navigation';
import { Mic, MicOff, Volume2, Loader2, X } from 'lucide-react';
import { getAdminVoiceCommands } from '../lib/voice-commands';
import { useAuthStore } from '../store/authStore';

const VoiceInterface = () => {
  const [isListening, setIsListening] = useState(false);
  const [lastWords, setLastWords] = useState('');
  const [isProcessing, setIsProcessing] = useState(false);
  const [feedback, setFeedback] = useState<string | null>(null);
  const [language, setLanguage] = useState<'en' | 'hi' | 'te'>('en');
  
  const router = useRouter();
  const { clearAuth } = useAuthStore();
  
  // Initialize Web Speech API
  const startRecognition = useCallback(() => {
    if (!('webkitSpeechRecognition' in window) && !('SpeechRecognition' in window)) {
      alert('Speech Recognition is not supported in this browser.');
      return;
    }

    const SpeechRecognition = (window as any).SpeechRecognition || (window as any).webkitSpeechRecognition;
    const recognition = new SpeechRecognition();
    
    recognition.lang = language === 'en' ? 'en-IN' : (language === 'hi' ? 'hi-IN' : 'te-IN');
    recognition.interimResults = true;
    recognition.continuous = false;

    recognition.onstart = () => {
      setIsListening(true);
      setLastWords('');
      setFeedback(null);
    };

    recognition.onresult = (event: any) => {
      const transcript = Array.from(event.results)
        .map((result: any) => result[0])
        .map((result: any) => result.transcript)
        .join('');
      
      setLastWords(transcript);
      
      if (event.results[0].isFinal) {
        processCommand(transcript);
      }
    };

    recognition.onerror = (event: any) => {
      console.error('Speech Recognition Error', event.error);
      setIsListening(false);
    };

    recognition.onend = () => {
      setIsListening(false);
    };

    recognition.start();
  }, [language]);

  const processCommand = (text: string) => {
    setIsProcessing(true);
    const commands = getAdminVoiceCommands(router, clearAuth);
    const lowerText = text.toLowerCase().trim();

    const matchedCommand = commands.find(cmd => 
      cmd.patterns.some(pattern => lowerText.includes(pattern.toLowerCase()))
    );

    if (matchedCommand) {
      setFeedback(matchedCommand.feedback[language]);
      
      // Voice Feedback (TTS)
      const utterance = new SpeechSynthesisUtterance(matchedCommand.feedback[language]);
      utterance.lang = language === 'en' ? 'en-IN' : (language === 'hi' ? 'hi-IN' : 'te-IN');
      window.speechSynthesis.speak(utterance);

      // Execute Action
      setTimeout(() => {
        matchedCommand.action();
        setIsProcessing(false);
        setLastWords('');
      }, 1500);
    } else {
      setFeedback(language === 'en' ? "Command not recognized" : (language === 'hi' ? "Samajh nahi aaya" : "Arthama kaledu"));
      setIsProcessing(false);
    }
  };

  return (
    <div className="fixed bottom-6 right-6 z-50 flex flex-col items-end gap-3">
      {/* Feedback Panel */}
      {(isListening || isProcessing || feedback) && (
        <div className="bg-white dark:bg-slate-900 border border-slate-200 dark:border-slate-800 shadow-2xl rounded-2xl p-4 w-72 animate-in slide-in-from-bottom-5">
          <div className="flex justify-between items-start mb-2">
            <span className="text-[10px] font-bold uppercase tracking-wider text-slate-400">
              {isListening ? 'Listening...' : (isProcessing ? 'Processing...' : 'Voice Assistant')}
            </span>
            <button onClick={() => { setIsListening(false); setFeedback(null); }} className="text-slate-400 hover:text-slate-600">
              <X size={14} />
            </button>
          </div>
          
          <p className="text-sm font-medium text-slate-800 dark:text-slate-100">
            {lastWords || feedback || (language === 'en' ? "How can I help you?" : (language === 'hi' ? "Main kaise madad kar sakti hoon?" : "Nenu meeku ela sahayapadagalanu?"))}
          </p>

          <div className="flex gap-2 mt-4">
            {['en', 'hi', 'te'].map(lang => (
              <button
                key={lang}
                onClick={() => setLanguage(lang as any)}
                className={`text-[10px] px-2 py-1 rounded-md transition-colors ${language === lang ? 'bg-green-100 text-green-700' : 'bg-slate-100 text-slate-500'}`}
              >
                {lang.toUpperCase()}
              </button>
            ))}
          </div>
        </div>
      )}

      {/* Main Mic Button */}
      <button
        onClick={startRecognition}
        className={`w-16 h-16 rounded-full flex items-center justify-center shadow-xl transition-all active:scale-95 ${
          isListening 
            ? 'bg-red-500 text-white animate-pulse' 
            : 'bg-green-600 text-white hover:bg-green-700'
        }`}
      >
        {isProcessing ? <Loader2 className="animate-spin" /> : (isListening ? <MicOff /> : <Mic />)}
      </button>
    </div>
  );
};

export default VoiceInterface;
