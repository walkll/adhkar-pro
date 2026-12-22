import React, { useState } from 'react';
import { BarChart3, BookOpen, CircleDot, Home, Settings } from 'lucide-react';
import { STRINGS } from './core/constants/strings';
import type { AppTab, CategoryId, Dhikr } from './core/types';
import { CategoriesScreen } from './features/adhkar/presentation/screens/CategoriesScreen';
import { DhikrListScreen } from './features/adhkar/presentation/screens/DhikrListScreen';
import { HomeScreen } from './features/adhkar/presentation/screens/HomeScreen';
import { MilestoneModal } from './features/notifications/presentation/components/MilestoneModal';
import { ReminderBanner } from './features/notifications/presentation/components/ReminderBanner';
import { OnboardingModal } from './features/onboarding/presentation/components/OnboardingModal';
import { SettingsScreen } from './features/settings/presentation/screens/SettingsScreen';
import { ShareCardModal } from './features/share/presentation/components/ShareCardModal';
import { StatisticsScreen } from './features/statistics/presentation/screens/StatisticsScreen';
import { TasbeehScreen } from './features/tasbeeh/presentation/screens/TasbeehScreen';
import { AppStateProvider, useAppState } from './shared/context/AppStateContext';

const AppShell: React.FC = () => {
  const { state } = useAppState();
  const lang = state.settings.language;
  const t = STRINGS[lang];

  const [activeTab, setActiveTab] = useState<AppTab>('home');
  const [selectedCategory, setSelectedCategory] = useState<CategoryId | null>(null);
  const [categoriesFilter, setCategoriesFilter] = useState<'all' | 'favorites'>('all');
  const [shareDhikr, setShareDhikr] = useState<Dhikr | null>(null);
  const [onboardingOpen, setOnboardingOpen] = useState(false);

  const openCategory = (categoryId: CategoryId) => {
    setSelectedCategory(categoryId);
    setActiveTab('categories');
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const navigateTab = (tab: AppTab) => {
    setActiveTab(tab);
    setSelectedCategory(null);
    if (tab === 'categories') {
      setCategoriesFilter('all');
    }
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const openFavorites = () => {
    setSelectedCategory(null);
    setCategoriesFilter('favorites');
    setActiveTab('categories');
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const navItems: Array<{ id: AppTab; label: string; icon: React.ComponentType<{ className?: string }> }> = [
    { id: 'home', label: t.navHome, icon: Home },
    { id: 'categories', label: t.navCategories, icon: BookOpen },
    { id: 'tasbeeh', label: t.navTasbeeh, icon: CircleDot },
    { id: 'statistics', label: t.navStats, icon: BarChart3 },
    { id: 'settings', label: t.navSettings, icon: Settings },
  ];

  return (
    <div className="min-h-screen bg-canvas text-primary flex flex-col">
      {/* Global Reminder Banner */}
      <ReminderBanner onOpenCategory={openCategory} />

      {/* Top Navigation Bar — clean 3-zone contract */}
      <header className="sticky top-0 z-30 h-[60px] bg-canvas/90 backdrop-blur-md border-b border-hairline">
        <div className="max-w-6xl mx-auto h-full px-4 sm:px-6 flex items-center justify-between gap-8">
          {/* Zone 1: Single-line Brand Wordmark */}
          <button
            type="button"
            onClick={() => navigateTab('home')}
            className="font-display text-2xl font-bold text-emerald-brand whitespace-nowrap shrink-0 cursor-pointer"
          >
            {lang === 'ar' ? t.appTitleArabic : t.appName}
          </button>

          {/* Zone 2: Desktop Single-Line Navigation Links */}
          <nav className="hidden md:flex items-center gap-6">
            {navItems.map((item) => {
              const active = activeTab === item.id;
              return (
                <button
                  key={item.id}
                  type="button"
                  onClick={() => navigateTab(item.id)}
                  className={`text-sm font-semibold whitespace-nowrap shrink-0 py-1 border-b-2 transition-colors cursor-pointer ${
                    active
                      ? 'text-emerald-brand border-[#D4AF37]'
                      : 'text-secondary border-transparent hover:text-primary'
                  }`}
                >
                  {item.label}
                </button>
              );
            })}
          </nav>

          {/* Zone 3: Single Primary Action */}
          <button
            type="button"
            onClick={() => openCategory('morning')}
            className="min-h-[38px] px-4 rounded-xl bg-emerald-brand text-white text-xs font-semibold hover:opacity-95 transition-opacity whitespace-nowrap shrink-0 cursor-pointer"
          >
            {t.quickMorning}
          </button>
        </div>
      </header>

      {/* Main Content Area */}
      <main className="flex-1 w-full max-w-6xl mx-auto px-4 sm:px-6 py-6 sm:py-8 pb-24 md:pb-12">
        {activeTab === 'home' && (
          <HomeScreen
            onOpenCategory={openCategory}
            onOpenFavorites={openFavorites}
            onOpenAllCategories={() => navigateTab('categories')}
            onShareDhikr={setShareDhikr}
          />
        )}

        {activeTab === 'categories' && selectedCategory && (
          <DhikrListScreen
            categoryId={selectedCategory}
            onBack={() => setSelectedCategory(null)}
            onShareDhikr={setShareDhikr}
          />
        )}

        {activeTab === 'categories' && !selectedCategory && (
          <CategoriesScreen
            initialFilter={categoriesFilter}
            onOpenCategory={openCategory}
            onShareDhikr={setShareDhikr}
          />
        )}

        {activeTab === 'tasbeeh' && <TasbeehScreen />}
        {activeTab === 'statistics' && <StatisticsScreen />}
        {activeTab === 'settings' && (
          <SettingsScreen onOpenOnboarding={() => setOnboardingOpen(true)} />
        )}
      </main>

      {/* Quiet Desktop Footer */}
      <footer className="hidden md:block border-t border-hairline py-6">
        <div className="max-w-6xl mx-auto px-6 flex items-center justify-between text-xs text-muted">
          <span>{t.appName} · {t.appTitleArabic}</span>
          <span>{t.sourceTag} · {lang === 'ar' ? 'يعمل بدون إنترنت بالكامل' : '100% offline-first'}</span>
        </div>
      </footer>

      {/* Mobile Bottom Navigation Bar */}
      <nav
        aria-label="Primary navigation"
        className="md:hidden fixed bottom-0 inset-x-0 z-40 bg-canvas/95 backdrop-blur-md border-t border-hairline pb-safe"
      >
        <div className="grid grid-cols-5 h-16">
          {navItems.map((item) => {
            const Icon = item.icon;
            const active = activeTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => navigateTab(item.id)}
                className={`flex flex-col items-center justify-center gap-1 transition-colors min-h-[44px] ${
                  active ? 'text-emerald-brand' : 'text-muted hover:text-primary'
                }`}
              >
                <Icon className="w-5 h-5" />
                <span className="text-[10px] font-semibold whitespace-nowrap">{item.label}</span>
              </button>
            );
          })}
        </div>
      </nav>

      {/* Modals */}
      <ShareCardModal dhikr={shareDhikr} onClose={() => setShareDhikr(null)} />
      <MilestoneModal />
      <OnboardingModal open={onboardingOpen} onClose={() => setOnboardingOpen(false)} />
    </div>
  );
};

export default function App() {
  return (
    <AppStateProvider>
      <AppShell />
    </AppStateProvider>
  );
}
