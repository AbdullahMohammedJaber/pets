import 'package:pets/core/data/response/pet/pet_model.dart';

/// Breeds offered in "Lineage" for each pet type, until the backend serves
/// them.
const Map<PetType, List<String>> petLineages = {
  PetType.dog: [
    'Golden Retriever',
    'Labrador',
    'German Shepherd',
    'Beagle',
    'Husky',
    'Poodle',
    'Mixed',
  ],
  PetType.cat: [
    'Persian',
    'Siamese',
    'British Shorthair',
    'Maine Coon',
    'Mixed',
  ],
  PetType.rabbit: ['Holland Lop', 'Netherland Dwarf', 'Lionhead', 'Mixed'],
  PetType.hamster: ['Syrian', 'Dwarf', 'Roborovski'],
  PetType.bird: ['Budgie', 'Parrot', 'Canary', 'Cockatiel'],
  PetType.turtle: ['Red-eared Slider', 'Tortoise', 'Box Turtle'],
  PetType.fish: ['Goldfish', 'Betta', 'Guppy', 'Angelfish'],
};
