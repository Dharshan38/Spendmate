// SpendMate Unified Global Theme & Dark Mode Engine
(function() {
  const THEME_KEY = 'spendmate_theme';

  function getSavedTheme() {
    return localStorage.getItem(THEME_KEY) || localStorage.getItem('campuscash_theme') || 'light';
  }

  function isSystemDark() {
    return window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
  }

  function resolveIsDark(theme) {
    if (theme === 'dark') return true;
    if (theme === 'light') return false;
    return isSystemDark();
  }

  function updateProfileButtons(savedTheme) {
    const lightBtn = document.getElementById('theme-light-btn');
    const darkBtn = document.getElementById('theme-dark-btn');
    const systemBtn = document.getElementById('theme-system-btn');
    if (!lightBtn && !darkBtn && !systemBtn) return;

    function styleButton(btn, isActive) {
      if (!btn) return;
      if (isActive) {
        btn.className = 'flex items-center justify-center gap-1.5 py-2.5 px-2 rounded-lg bg-primary/20 border-2 border-primary text-primary font-bold text-body-sm transition-all shadow-xs scale-[1.02]';
      } else {
        btn.className = 'flex items-center justify-center gap-1.5 py-2.5 px-2 rounded-lg border border-transparent text-on-surface-variant hover:bg-surface-container-low text-body-sm transition-colors';
      }
    }

    styleButton(lightBtn, savedTheme === 'light');
    styleButton(darkBtn, savedTheme === 'dark');
    styleButton(systemBtn, savedTheme === 'system');
  }

  function applyTheme(theme) {
    const isDark = resolveIsDark(theme);
    const root = document.documentElement;
    
    if (isDark) {
      root.classList.add('dark');
      root.classList.remove('light');
      root.setAttribute('data-theme', 'dark');
    } else {
      root.classList.remove('dark');
      root.classList.add('light');
      root.setAttribute('data-theme', 'light');
    }

    // Update active state in profile settings buttons
    updateProfileButtons(theme);

    // Update floating toggle badge label if present
    const lbl = document.getElementById('theme-label-badge');
    const icon = document.getElementById('theme-toggle-icon');
    if (lbl) {
      if (theme === 'system') {
        lbl.textContent = `Auto (${isDark ? 'Dark' : 'Light'})`;
      } else {
        lbl.textContent = isDark ? 'Dark' : 'Light';
      }
    }
    if (icon) {
      icon.textContent = isDark ? 'dark_mode' : 'light_mode';
    }
  }

  window.setSpendMateTheme = function(theme) {
    localStorage.setItem(THEME_KEY, theme);
    applyTheme(theme);
  };
  window.setCampusCashTheme = window.setSpendMateTheme;
  window.getSpendMateTheme = getSavedTheme;

  // Immediate synchronous execution in <head> to prevent any flash of unstyled light content
  applyTheme(getSavedTheme());

  // Listen to OS system theme changes in real time
  if (window.matchMedia) {
    window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => {
      if (getSavedTheme() === 'system') {
        applyTheme('system');
      }
    });
  }

  // DOMContentLoaded hook for button binding & floating toggle injection
  function initThemeUI() {
    const current = getSavedTheme();
    applyTheme(current);

    const lightBtn = document.getElementById('theme-light-btn');
    const darkBtn = document.getElementById('theme-dark-btn');
    const systemBtn = document.getElementById('theme-system-btn');

    if (lightBtn) lightBtn.addEventListener('click', () => window.setSpendMateTheme('light'));
    if (darkBtn) darkBtn.addEventListener('click', () => window.setSpendMateTheme('dark'));
    if (systemBtn) systemBtn.addEventListener('click', () => window.setSpendMateTheme('system'));

    // Inject floating theme switcher badge for quick 1-click toggling across any page
    if (!document.getElementById('floating-theme-toggle') && document.body) {
      const toggle = document.createElement('button');
      toggle.id = 'floating-theme-toggle';
      toggle.className = 'fixed top-3 right-3 z-50 flex items-center gap-1.5 px-3 py-1.5 rounded-full text-xs font-semibold shadow-md backdrop-blur-md transition-all duration-200 cursor-pointer border border-outline-variant/30 bg-surface/90 text-on-surface hover:scale-105';
      const isDark = document.documentElement.classList.contains('dark');
      const labelText = current === 'system' ? `Auto (${isDark ? 'Dark' : 'Light'})` : (isDark ? 'Dark' : 'Light');
      const iconName = isDark ? 'dark_mode' : 'light_mode';
      toggle.innerHTML = `<span class="material-symbols-outlined text-[16px]" id="theme-toggle-icon">${iconName}</span><span id="theme-label-badge">${labelText}</span>`;
      
      toggle.onclick = () => {
        const isCurrentlyDark = document.documentElement.classList.contains('dark');
        const next = isCurrentlyDark ? 'light' : 'dark';
        window.setSpendMateTheme(next);
      };
      document.body.appendChild(toggle);
    }
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initThemeUI);
  } else {
    initThemeUI();
  }
})();
