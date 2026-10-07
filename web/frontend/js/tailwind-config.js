tailwind.config = {
  theme: {
    extend: {
      fontFamily: {
        arcade: ['"Luckiest Guy"', 'cursive'],
        sans: ['"Montserrat"', 'sans-serif'],
      },
      colors: {
        ruco: {
          yellow: '#FFDF00',
          gold: '#F59E0B',
          amber: '#D97706',
          blue: '#0284C7',
          cyan: '#38BDF8',
          navy: '#060B19',
          dark: '#0B132B',
          grass: '#15803D',
          field: '#0d3b24',
          crimson: '#EF4444',
        }
      },
      boxShadow: {
        'arcade-pill-gold': '0 8px 0 #B45309, 0 16px 28px rgba(245, 158, 11, 0.45)',
        'arcade-pill-cyan': '0 8px 0 #0369A1, 0 16px 28px rgba(14, 165, 233, 0.45)',
        'arcade-pill-card': '0 10px 0 rgba(0,0,0,0.6), 0 20px 35px rgba(0,0,0,0.7)',
        'glow-gold': '0 0 35px rgba(255, 223, 0, 0.45)',
        'glow-cyan': '0 0 35px rgba(56, 189, 248, 0.45)',
      }
    }
  }
}
