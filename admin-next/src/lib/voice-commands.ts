export type VoiceCommand = {
  patterns: string[];
  action: () => void;
  feedback: {
    en: string;
    hi: string;
    te: string;
  };
};

export const getAdminVoiceCommands = (router: any, logout: () => void): VoiceCommand[] => [
  {
    patterns: ['go to dashboard', 'dashboard par jayein', 'dashboard ku vellandi'],
    action: () => router.push('/dashboard'),
    feedback: {
      en: 'Opening dashboard',
      hi: 'Dashboard khul raha hai',
      te: 'Dashboard terustunnamu'
    }
  },
  {
    patterns: ['view audit logs', 'audit logs dikhayein', 'audit logs chupinchandi'],
    action: () => router.push('/audit'),
    feedback: {
      en: 'Navigating to audit logs',
      hi: 'Audit logs dikha rahe hain',
      te: 'Audit logs chupistunnamu'
    }
  },
  {
    patterns: ['manage team', 'team dekhein', 'team ni chudandi'],
    action: () => router.push('/team'),
    feedback: {
      en: 'Opening team management',
      hi: 'Team management khul raha hai',
      te: 'Team management terustunnamu'
    }
  },
  {
    patterns: ['open settings', 'settings kholiye', 'settings teruvandi'],
    action: () => router.push('/settings/mfa'),
    feedback: {
      en: 'Opening settings',
      hi: 'Settings khul rahi hain',
      te: 'Settings terustunnamu'
    }
  },
  {
    patterns: ['logout', 'bahar nikle', 'logout cheyyandi'],
    action: () => logout(),
    feedback: {
      en: 'Logging you out',
      hi: 'Logout ho raha hai',
      te: 'Logout chestunnamu'
    }
  }
];
