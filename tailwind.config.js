/** @type {import('tailwindcss').Config} */
export default {
  content: ['./index.html', './src/**/*.{js,ts,jsx,tsx}'],
  theme: {
    extend: {
      colors: {
        chick: {
          // Primary athletic & organic tones (matching logo)
          yellow: '#539E52',      // Healthy leaf green from logo
          golden: '#E86E25',      // Energetic logo orange
          sunset: '#D95B14',      // Deep orange highlight
          
          // Accent colors
          orange: '#E86E25',      // Vibrant athletic orange
          red: '#EA580C',         // Energy red-orange
          
          // Athletic performance slates and charcoal darks
          brown: '#1E1E1E',       // Dark charcoal athletic slate
          darkBrown: '#151515',   // Sleek dark gray
          lightBrown: '#333333',  // Slate gray accent
          dark: '#111111',        // Sleek deep performance black
          
          // Clean fitness neutrals
          cream: '#F4F6F3',       // Sleek clean fitness light-gray background
          beige: '#E6EAE4',       // Premium card backdrop
          white: '#FFFFFF',       // Clean white
          
          // Supporting colors
          sage: '#539E52',        // Matches fresh health green
          charcoal: '#111111',    // Matches deep performance black
        },
        // Keep ramen for backwards compatibility
        ramen: {
          red: '#E63946',
          dark: '#2D1B00',
          charcoal: '#1A1A1A',
          cream: '#FFF8E7',
          beige: '#F4E4C1',
          gold: '#F5A623',
          sesame: '#D4C5A9',
          seaweed: '#1F2937',
          kimchi: '#FF6B35'
        },
        cream: {
          100: '#FFF8E7',  // Light cream (matches chick-cream)
          200: '#F4E4C1',  // Medium cream (matches chick-beige)
        }
      },
      fontFamily: {
        'pretendard': ['Pretendard', 'system-ui', 'sans-serif'],
        'noto-kr': ['Noto Serif KR', 'serif'],
        'playfair': ['Playfair Display', 'serif']
      },
      animation: {
        'fade-in': 'fadeIn 0.5s ease-in-out',
        'slide-up': 'slideUp 0.4s ease-out',
        'bounce-gentle': 'bounceGentle 0.6s ease-out',
        'scale-in': 'scaleIn 0.3s ease-out'
      },
      keyframes: {
        fadeIn: {
          '0%': { opacity: '0' },
          '100%': { opacity: '1' }
        },
        slideUp: {
          '0%': { transform: 'translateY(20px)', opacity: '0' },
          '100%': { transform: 'translateY(0)', opacity: '1' }
        },
        bounceGentle: {
          '0%, 20%, 50%, 80%, 100%': { transform: 'translateY(0)' },
          '40%': { transform: 'translateY(-4px)' },
          '60%': { transform: 'translateY(-2px)' }
        },
        scaleIn: {
          '0%': { transform: 'scale(0.95)', opacity: '0' },
          '100%': { transform: 'scale(1)', opacity: '1' }
        }
      }
    },
  },
  plugins: [],
};