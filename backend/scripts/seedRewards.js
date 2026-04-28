const { Reward } = require('../models');

const seedRewards = async () => {
  try {
    const rewards = [
      { name: 'Diamond Badge', cost: 500, icon: '💎', type: 'Badge' },
      { name: 'Dark Gold Theme', cost: 1000, icon: '🎨', type: 'Theme' },
      { name: 'Rocket Profile Icon', cost: 200, icon: '🚀', type: 'Icon' },
      { name: 'Early Bird Medal', cost: 300, icon: '🌅', type: 'Badge' },
    ];

    for (const r of rewards) {
      await Reward.findOrCreate({
        where: { name: r.name },
        defaults: r
      });
    }
    console.log('Rewards seeded successfully!');
  } catch (error) {
    console.error('Error seeding rewards:', error);
  }
};

seedRewards();
