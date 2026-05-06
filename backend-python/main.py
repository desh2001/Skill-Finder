from fastapi import FastAPI
from pydantic import BaseModel
import pandas as pd
import numpy as np
import joblib
from math import radians, sin, cos, sqrt, atan2

# -------------------------------
# Load model + data
# -------------------------------
model        = joblib.load("model_rf.pkl")
scaler       = joblib.load("scaler.pkl")
feature_cols = joblib.load("features.pkl")
df           = joblib.load("data_clean.pkl")

app = FastAPI()

# -------------------------------
# Haversine distance
# -------------------------------
def haversine(lat1, lon1, lat2, lon2):
    R = 6371
    dlat = radians(lat2 - lat1)
    dlon = radians(lon2 - lon1)
    a = sin(dlat/2)**2 + cos(radians(lat1)) * cos(radians(lat2)) * sin(dlon/2)**2
    return R * 2 * atan2(sqrt(a), sqrt(1 - a))

# -------------------------------
# Request model
# -------------------------------
class RequestData(BaseModel):
    latitude: float
    longitude: float
    category: str

# -------------------------------
# Recommend endpoint
# -------------------------------
@app.post("/recommend")
def recommend(data: RequestData):

    filtered = df[
        df['Category'].str.strip().str.lower() == data.category.strip().lower()
    ].copy()

    if filtered.empty:
        return {"error": f"No providers found for category: {data.category}"}

    # Real-time distance from user's town
    filtered['distance_km'] = filtered.apply(
        lambda r: haversine(data.latitude, data.longitude, r['Latitude'], r['longitude']),
        axis=1
    )

    # ✅ HARD CUTOFF — only show providers within 50km
    nearby = filtered[filtered['distance_km'] <= 50].copy()

    # If nobody within 50km, relax to 100km
    if nearby.empty:
        nearby = filtered[filtered['distance_km'] <= 100].copy()

    # If still empty, take closest 5 regardless
    if nearby.empty:
        nearby = filtered.nsmallest(5, 'distance_km').copy()

    # ML prediction using same 3 features
    X = nearby[feature_cols]
    X_scaled = scaler.transform(X)
    nearby['ml_score'] = model.predict(X_scaled)

    # ✅ Distance penalty — exponential, hits hard beyond 20km
    nearby['distance_penalty'] = np.exp(-nearby['distance_km'] / 20)

    # Final score
    nearby['final_score'] = nearby['ml_score'] * nearby['distance_penalty']

    top = nearby.sort_values('final_score', ascending=False).head(3)

    return {
        "results": [
            {
                "id":               str(row.get("ID", idx)),
                "name":             str(row.get("Name", f"Provider_{idx}")),
                "category":         data.category,
                "latitude":         row['Latitude'],
                "longitude":        row['longitude'],
                "distance_km":      round(row['distance_km'], 2),
                "score":            round(float(row['final_score']), 2),
                "feedback_stars":   row['Feedback Stars'],
                "experience_years": row['Experience Years'],
            }
            for idx, (_, row) in enumerate(top.iterrows())
        ]
    }

# -------------------------------
# Details endpoint
# -------------------------------
@app.get("/details/{item_id}")
def get_details(item_id: int):
    item = df[df["ID"] == item_id]
    if item.empty:
        return {"error": "Not found"}
    row = item.iloc[0]
    return {
        "id":       int(row["ID"]),
        "name":     row.get("Name", ""),
        "latitude":  row["Latitude"],
        "longitude": row["longitude"],
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)