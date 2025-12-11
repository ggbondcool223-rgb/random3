class SelectTemplate {
  final String name;
  final List<String> items;

  const SelectTemplate({
    required this.name,
    required this.items,
  });
}

class TemplateData {
  static List<SelectTemplate> getTemplates() {
    return [
      SelectTemplate(
        name: 'Today\'s Meal',
        items: [
          'Pizza',
          'Burger',
          'Sushi',
          'Pasta',
          'Salad',
          'Steak',
          'Ramen',
          'Tacos',
          'Fried Chicken',
          'Sandwich',
        ],
      ),
      SelectTemplate(
        name: 'Weekend Activity',
        items: [
          'Movie',
          'Shopping',
          'Park',
          'Museum',
          'Beach',
          'Hiking',
          'Restaurant',
          'Concert',
          'Sports',
          'Reading',
        ],
      ),
      SelectTemplate(
        name: 'Movie Recommendation',
        items: [
          'Action',
          'Comedy',
          'Drama',
          'Horror',
          'Sci-Fi',
          'Romance',
          'Thriller',
          'Animation',
          'Documentary',
          'Fantasy',
        ],
      ),
      SelectTemplate(
        name: 'Travel Destination',
        items: [
          'Paris',
          'Tokyo',
          'New York',
          'London',
          'Barcelona',
          'Bali',
          'Dubai',
          'Rome',
          'Sydney',
          'Bangkok',
        ],
      ),
      SelectTemplate(
        name: 'Exercise Type',
        items: [
          'Running',
          'Swimming',
          'Cycling',
          'Yoga',
          'Gym',
          'Dancing',
          'Tennis',
          'Basketball',
          'Walking',
          'Pilates',
        ],
      ),
    ];
  }
}
