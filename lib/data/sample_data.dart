import '../core/theme/app_colors.dart';
import 'models.dart';

/// The demo mode pool, and the source of [starterRecipes]. These match the dishes on the design canvas.
final sampleRecipes = <Recipe>[
  const Recipe(
    id: 'gochujang-chicken',
    title: 'Crispy gochujang chicken',
    source: RecipeSource.reel,
    sourceUrl: 'https://www.instagram.com/reel/example1/',
    minutes: 35,
    portions: 4,
    difficulty: Difficulty.medium,
    freezes: true,
    isNew: true,
    mainTag: 'Chicken',
    color: AppColors.pink,
    ingredients: [
      Ingredient(name: 'Chicken thighs', quantity: 800, unit: 'g', aisle: Aisle.meat),
      Ingredient(name: 'Gochujang', quantity: 3, unit: 'tbsp', aisle: Aisle.pantry),
      Ingredient(name: 'Honey', quantity: 2, unit: 'tbsp', aisle: Aisle.pantry, guessed: true),
      Ingredient(name: 'Soy sauce', quantity: 2, unit: 'tbsp', aisle: Aisle.pantry),
      Ingredient(name: 'Garlic cloves', quantity: 4, aisle: Aisle.veg),
      Ingredient(name: 'Cornstarch', quantity: 4, unit: 'tbsp', aisle: Aisle.pantry),
      Ingredient(name: 'Spring onions', quantity: 3, aisle: Aisle.veg),
      Ingredient(name: 'Rice', quantity: 300, unit: 'g', aisle: Aisle.pantry),
    ],
    steps: [
      'Cut the chicken into bite-size pieces and toss in cornstarch with a pinch of salt.',
      'Fry in a thin layer of oil until golden and crisp, about 8 minutes.',
      'Mix gochujang, honey, soy sauce and grated garlic in a small pan and bubble for 1 minute.',
      'Toss the chicken in the sauce, top with spring onions and serve with rice.',
    ],
  ),
  const Recipe(
    id: 'green-shakshuka',
    title: 'Green shakshuka',
    source: RecipeSource.tiktok,
    sourceUrl: 'https://www.tiktok.com/@example/video/1',
    minutes: 25,
    portions: 4,
    vegetarian: true,
    timesCooked: 3,
    mainTag: 'Veggie',
    color: AppColors.mint,
    ingredients: [
      Ingredient(name: 'Eggs', quantity: 8, aisle: Aisle.dairy),
      Ingredient(name: 'Spinach', quantity: 200, unit: 'g', aisle: Aisle.veg),
      Ingredient(name: 'Leeks', quantity: 2, aisle: Aisle.veg),
      Ingredient(name: 'Garlic cloves', quantity: 2, aisle: Aisle.veg),
      Ingredient(name: 'Feta', quantity: 150, unit: 'g', aisle: Aisle.dairy),
      Ingredient(name: 'Pita', quantity: 4, aisle: Aisle.bakery),
    ],
    steps: [
      'Soften sliced leeks and garlic in olive oil for 6 minutes.',
      'Add spinach and stir until wilted. Season well.',
      'Make wells, crack in the eggs, cover and cook until the whites set.',
      'Crumble feta on top and serve with warm pita.',
    ],
  ),
  const Recipe(
    id: 'lemon-orzo-bake',
    title: 'Lemon orzo bake',
    source: RecipeSource.reel,
    sourceUrl: 'https://www.instagram.com/reel/example2/',
    minutes: 40,
    portions: 6,
    vegetarian: true,
    timesCooked: 2,
    loved: true,
    color: AppColors.sun,
    ingredients: [
      Ingredient(name: 'Orzo', quantity: 400, unit: 'g', aisle: Aisle.pantry),
      Ingredient(name: 'Lemons', quantity: 2, aisle: Aisle.veg),
      Ingredient(name: 'Spinach', quantity: 100, unit: 'g', aisle: Aisle.veg),
      Ingredient(name: 'Parmesan', quantity: 80, unit: 'g', aisle: Aisle.dairy),
      Ingredient(name: 'Vegetable stock', quantity: 1, unit: 'l', aisle: Aisle.pantry),
      Ingredient(name: 'Garlic cloves', quantity: 3, aisle: Aisle.veg),
    ],
    steps: [
      'Heat the oven to 200°C.',
      'Mix orzo, stock, lemon zest and juice, garlic and spinach in a baking dish.',
      'Bake covered for 25 minutes, then stir in the parmesan and bake 5 more.',
    ],
  ),
  const Recipe(
    id: 'beef-lentil-ragu',
    title: 'Beef & lentil ragu',
    source: RecipeSource.tiktok,
    sourceUrl: 'https://www.tiktok.com/@example/video/2',
    minutes: 60,
    portions: 8,
    freezes: true,
    timesCooked: 4,
    mainTag: 'Beef',
    color: AppColors.tomato,
    ingredients: [
      Ingredient(name: 'Minced beef', quantity: 500, unit: 'g', aisle: Aisle.meat),
      Ingredient(name: 'Red lentils', quantity: 250, unit: 'g', aisle: Aisle.pantry),
      Ingredient(name: 'Chopped tomatoes', quantity: 2, unit: 'cans', aisle: Aisle.pantry),
      Ingredient(name: 'Onions', quantity: 2, aisle: Aisle.veg),
      Ingredient(name: 'Carrots', quantity: 2, aisle: Aisle.veg),
      Ingredient(name: 'Garlic cloves', quantity: 3, aisle: Aisle.veg),
      Ingredient(name: 'Pasta', quantity: 500, unit: 'g', aisle: Aisle.pantry),
    ],
    steps: [
      'Brown the beef in a large pot, then add diced onion, carrot and garlic.',
      'Stir in lentils, tomatoes and one can of water.',
      'Simmer gently for 40 minutes, stirring now and then.',
      'Serve over pasta. Freeze extra portions flat in bags.',
    ],
  ),
  const Recipe(
    id: 'miso-salmon-tray',
    title: 'Miso salmon tray',
    source: RecipeSource.tiktok,
    sourceUrl: 'https://www.tiktok.com/@example/video/3',
    minutes: 25,
    portions: 4,
    mainTag: 'Fish',
    color: AppColors.grape,
    ingredients: [
      Ingredient(name: 'Salmon fillets', quantity: 4, aisle: Aisle.meat),
      Ingredient(name: 'White miso', quantity: 2, unit: 'tbsp', aisle: Aisle.pantry),
      Ingredient(name: 'Broccoli', quantity: 1, unit: 'head', aisle: Aisle.veg),
      Ingredient(name: 'Rice', quantity: 300, unit: 'g', aisle: Aisle.pantry),
    ],
    steps: [
      'Brush salmon with miso mixed with a little honey.',
      'Roast with broccoli at 210°C for 12–14 minutes.',
      'Serve over rice.',
    ],
  ),
  const Recipe(
    id: 'chickpea-curry',
    title: 'Chickpea spinach curry',
    source: RecipeSource.reel,
    sourceUrl: 'https://www.instagram.com/reel/example3/',
    minutes: 30,
    portions: 6,
    vegetarian: true,
    freezes: true,
    mainTag: 'Veggie',
    color: AppColors.lime,
    ingredients: [
      Ingredient(name: 'Chickpeas', quantity: 2, unit: 'cans', aisle: Aisle.pantry),
      Ingredient(name: 'Coconut milk', quantity: 1, unit: 'can', aisle: Aisle.pantry),
      Ingredient(name: 'Spinach', quantity: 200, unit: 'g', aisle: Aisle.veg),
      Ingredient(name: 'Onions', quantity: 1, aisle: Aisle.veg),
      Ingredient(name: 'Curry paste', quantity: 3, unit: 'tbsp', aisle: Aisle.pantry),
      Ingredient(name: 'Rice', quantity: 400, unit: 'g', aisle: Aisle.pantry),
    ],
    steps: [
      'Fry the onion until soft, then the curry paste for a minute.',
      'Add chickpeas and coconut milk and simmer 15 minutes.',
      'Stir through the spinach and serve with rice.',
    ],
  ),
];

/// Offered to a kitchen with an empty pool: the sample dishes without their
/// made-up links and history.
final starterRecipes = <Recipe>[
  for (final r in sampleRecipes)
    Recipe(
      id: r.id,
      title: r.title,
      source: RecipeSource.manual,
      minutes: r.minutes,
      portions: r.portions,
      ingredients: r.ingredients,
      steps: r.steps,
      color: r.color,
      difficulty: r.difficulty,
      vegetarian: r.vegetarian,
      freezes: r.freezes,
      mainTag: r.mainTag,
    ),
];

/// Which sample recipes the partner already swiped yes on.
const samplePartnerYes = {'lemon-orzo-bake', 'beef-lentil-ragu', 'chickpea-curry'};

/// Starting menu: two dishes already matched, as on the home screen design.
const sampleMenu = [MenuEntry(recipeId: 'gochujang-chicken', portions: 4), MenuEntry(recipeId: 'green-shakshuka', portions: 4)];
