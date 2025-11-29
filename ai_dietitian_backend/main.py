from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from dietitian_ai import get_dietitian_answer
from diet_plan_logic import get_diet_plan  # <-- NEW import

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- Chat endpoint (works as before) ---
class ChatRequest(BaseModel):
    message: str

@app.post("/chat")
async def chat(request: ChatRequest):
    prompt = request.message
    answer = get_dietitian_answer(prompt)
    return {"reply": answer}


# --- Diet plan endpoint (called by 'Get Diet Plan' button in app) ---
class DietPlanRequest(BaseModel):
    age: int
    gender: str
    height: str
    weight: str
    diet_type: str
    activity: str
    goal: str
    allergies: str = ""
    diseases: str = ""

@app.post("/diet-recommendation")
async def diet_recommendation(request: DietPlanRequest):
    result = get_diet_plan(
        age=request.age,
        gender=request.gender,
        height=request.height,
        weight=request.weight,
        diet_type=request.diet_type,
        activity=request.activity,
        goal=request.goal,
        allergies=request.allergies,
        diseases=request.diseases,
    )
    return result
