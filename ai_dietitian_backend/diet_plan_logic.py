def get_diet_plan(
    age, gender, height, weight, diet_type, activity, goal, allergies="", diseases=""
):
    # Robust conversions
    try:
        weight_val = float(weight)
    except:
        weight_val = 60
    try:
        height_val = float(height)
    except:
        height_val = 165
    try:
        age_val = int(age)
    except:
        age_val = 25

    # Calories and basic plan
    calories = 0
    plan = ""
    protein = 0
    carbs = 0
    fats = 0

    if str(goal).lower() == "weight loss":
        calories = int(weight_val * 22 - 500)
        protein = int(weight_val * 1.4)
        carbs = int(calories * 0.45 / 4)
        fats = int(calories * 0.25 / 9)
        plan = "Eat protein-rich foods, lots of veggies, avoid sugar & deep-fried items. Use whole grains, limit rice/bread. Walk 30 min daily. Track calories."
    elif str(goal).lower() == "muscle gain":
        calories = int(weight_val * 22 + 400)
        protein = int(weight_val * 2.0)
        carbs = int(calories * 0.50 / 4)
        fats = int(calories * 0.25 / 9)
        plan = "High protein (chicken, paneer, lentils, whey), healthy carbs (rice, roti, potatoes, oats). Eat every 3 hours. Combine with resistance training and good sleep."
    elif str(goal).lower() == "weight gain":
        calories = int(weight_val * 24 + 200)
        protein = int(weight_val * 1.2)
        carbs = int(calories * 0.55 / 4)
        fats = int(calories * 0.30 / 9)
        plan = "Calorie dense foods: dry fruits, milkshakes, paneer, peanut butter, potatoes, rice, ghee. Frequent and bigger meals, never skip breakfast."
    else:
        calories = int(weight_val * 22)
        protein = int(weight_val * 1.0)
        carbs = int(calories * 0.55 / 4)
        fats = int(calories * 0.25 / 9)
        plan = "Balanced diet: dal, sabzi, roti/rice, curd, fruit, nuts. Control sugar and fried foods."

    # Water intake
    water = round(weight_val * 0.033, 2)  # liters/day

    # Supplement suggestion
    supplements = []
    if "vegetarian" in diet_type.lower():
        supplements.append("Vitamin B12")
        supplements.append("Omega-3 (from flaxseed/chia)")
    if "female" in gender.lower() and age_val > 45:
        supplements.append("Calcium + Vitamin D3")
    if "anemia" in diseases.lower():
        supplements.append("Iron (consult doctor)")
    if "muscle" in goal.lower():
        supplements.append("Whey Protein (optional)")

    # Personalized tips
    tips = []
    if age_val > 50:
        tips.append("Include more calcium-rich foods for bone health.")
    if "diabetes" in diseases.lower():
        tips.append("Monitor carb intake. Prefer whole grains & avoid sugary snacks.")
    if "hypertension" in diseases.lower():
        tips.append("Reduce salt. Include potassium-rich foods (banana, spinach).")
    if allergies:
        tips.append(f"Always check food labels for: {allergies}.")

    # Motivational quote
    quote = "“Every healthy choice you make is an investment in your future!”"

    # Sample meal plan with timings
    if str(diet_type).lower() == "vegetarian":
        sample_meal = {
            "breakfast": "8:00 AM - Oats + milk + banana + nuts",
            "mid_morning": "10:30 AM - Fruit or coconut water",
            "lunch": "1:00 PM - Dal + sabzi + 2 roti + salad",
            "snack": "4:30 PM - Curd + roasted chana",
            "dinner": "8:00 PM - Paneer/tofu + roti + sabzi + salad",
        }
    else:
        sample_meal = {
            "breakfast": "8:00 AM - Eggs + toast + fruit",
            "mid_morning": "10:30 AM - Buttermilk or yogurt",
            "lunch": "1:00 PM - Chicken/fish + rice + veggies",
            "snack": "4:30 PM - Nuts or protein shake",
            "dinner": "8:00 PM - Grilled chicken/fish + rice/roti + salad",
        }

    return {
        "info": {
            "age": age_val,
            "gender": gender,
            "height_cm": height_val,
            "weight_kg": weight_val,
            "diet_type": diet_type,
            "activity": activity,
            "goal": goal,
        },
        "plan": plan,
        "calories": f"{calories} kcal/day",
        "macros": {
            "protein": f"{protein}g",
            "carbs": f"{carbs}g",
            "fats": f"{fats}g",
        },
        "water_intake": f"{water} liters/day",
        "allergies": allergies,
        "diseases": diseases,
        "supplements": supplements,
        "tips": tips,
        "motivational_quote": quote,
        "sample_meal": sample_meal
    }
