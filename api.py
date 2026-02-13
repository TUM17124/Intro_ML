from fastapi import FastAPI
from pydantic import BaseModel
import joblib
import pandas as pd
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

model = joblib.load("models/titanic_model.pkl")


# JSON request model
class Passenger(BaseModel):
    pclass: int
    age: float
    sex: int
    


@app.get("/")
def home():
    return {"message": "Titanic ML API Running"}


@app.post("/predict")
def predict(passenger: Passenger):

    data = pd.DataFrame({
        "Pclass": [passenger.pclass],
        "Age": [passenger.age],
        "Sex": [passenger.sex]
        
    })

    prediction = model.predict(data)[0]

    return {"prediction": int(prediction)}


app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
