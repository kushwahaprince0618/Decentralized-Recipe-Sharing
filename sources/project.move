module MyModule::RecipeSharing {
    use aptos_framework::signer;
    use std::string::{Self, String};
    use std::vector;

    /// Struct representing a recipe with basic details
    struct Recipe has store, key {
        title: String,           // Recipe title
        ingredients: String,     // Ingredients list as a string
        instructions: String,    // Cooking instructions
        creator: address,        // Address of recipe creator
        rating_sum: u64,        // Sum of all ratings
        rating_count: u64,      // Number of ratings received
    }

    /// Struct to store all recipes for a user
    struct RecipeCollection has store, key {
        recipes: vector<Recipe>,  // Vector of recipes
    }

    /// Function to create and share a new recipe
    public fun create_recipe(
        creator: &signer, 
        title: String, 
        ingredients: String, 
        instructions: String
    ) acquires RecipeCollection {
        let creator_addr = signer::address_of(creator);
        
        let new_recipe = Recipe {
            title,
            ingredients,
            instructions,
            creator: creator_addr,
            rating_sum: 0,
            rating_count: 0,
        };

        // If user doesn't have a collection yet, create one
        if (!exists<RecipeCollection>(creator_addr)) {
            let collection = RecipeCollection {
                recipes: vector::empty<Recipe>(),
            };
            move_to(creator, collection);
        };

        // Add recipe to user's collection
        let collection = borrow_global_mut<RecipeCollection>(creator_addr);
        vector::push_back(&mut collection.recipes, new_recipe);
    }

    /// Function to rate a recipe (1-5 stars)
    public fun rate_recipe(
        rater: &signer,
        recipe_owner: address,
        recipe_index: u64,
        rating: u64
    ) acquires RecipeCollection {
        // Ensure rating is between 1-5
        assert!(rating >= 1 && rating <= 5, 1);
        
        let collection = borrow_global_mut<RecipeCollection>(recipe_owner);
        let recipe = vector::borrow_mut(&mut collection.recipes, recipe_index);
        
        // Update rating statistics
        recipe.rating_sum = recipe.rating_sum + rating;
        recipe.rating_count = recipe.rating_count + 1;
    }
}