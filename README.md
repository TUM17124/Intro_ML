# Titanic Survival Predictor

A Flutter + FastAPI app that predicts whether a passenger would survive the Titanic disaster using a simple Decision Tree model.

## Features
- Input: Passenger class, sex, age
- Backend: FastAPI + scikit-learn
- Frontend: Clean Flutter UI with loading state & nice feedback

## Tech Stack
- Frontend: Flutter (Dart)
- Backend: FastAPI (Python)
- Model: DecisionTreeClassifier from scikit-learn
- Model file: `titanic_model.pkl`

## How to Run Locally

### Backend
1. Install dependencies
   ```bash
   pip install fastapi uvicorn pandas scikit-learn joblib