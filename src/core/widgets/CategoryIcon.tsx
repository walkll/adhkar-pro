import React from 'react';
import {
  BookMarked,
  BookOpen,
  Compass,
  Feather,
  HeartHandshake,
  Moon,
  Navigation,
  ShieldCheck,
  Sparkles,
  Star,
  Sun,
  Sunrise,
  Sunset,
  Utensils,
} from 'lucide-react';

interface CategoryIconProps {
  name: string;
  className?: string;
}

export const CategoryIcon: React.FC<CategoryIconProps> = ({ name, className = 'w-5 h-5' }) => {
  switch (name) {
    case 'Sunrise':
      return <Sunrise className={className} />;
    case 'Sunset':
      return <Sunset className={className} />;
    case 'Moon':
      return <Moon className={className} />;
    case 'Sun':
      return <Sun className={className} />;
    case 'Sparkles':
      return <Sparkles className={className} />;
    case 'Compass':
      return <Compass className={className} />;
    case 'Navigation':
      return <Navigation className={className} />;
    case 'Utensils':
      return <Utensils className={className} />;
    case 'HeartHandshake':
      return <HeartHandshake className={className} />;
    case 'ShieldCheck':
      return <ShieldCheck className={className} />;
    case 'Feather':
      return <Feather className={className} />;
    case 'BookOpen':
      return <BookOpen className={className} />;
    case 'BookMarked':
      return <BookMarked className={className} />;
    case 'Star':
    default:
      return <Star className={className} />;
  }
};
