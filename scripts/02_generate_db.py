"""Builds churn.db: a SYNTHETIC dataset that mimics the structure and rough
statistics of the IBM/Kaggle Telco Customer Churn data (7,043 customers, ~26-27% churn).
Run:  python 02_generate_db.py
"""
import sqlite3, random, math, string, os

SEED, N = 42, 7043
random.seed(SEED)
HERE = os.path.dirname(os.path.abspath(__file__))
DB = os.path.join(HERE, "..", "data", "raw", "churn.db")

def choice(opts, weights): return random.choices(opts, weights)[0]
def cust_id(i):
    r = random.Random(i)
    return f"{r.randint(1000,9999)}-{''.join(r.choice(string.ascii_uppercase) for _ in range(5))}"

rows_c, rows_s, rows_b, rows_l = [], [], [], []
seen = set()
for i in range(N):
    cid = cust_id(i)
    while cid in seen: cid += "X"
    seen.add(cid)

    senior = int(random.random() < 0.162)
    partner = choice(["Yes","No"], [0.48,0.52])
    dependents = "Yes" if random.random() < (0.05 if partner=="No" else 0.40) and not senior else "No"
    rows_c.append((cid, choice(["Male","Female"],[0.505,0.495]), senior, partner, dependents))

    phone = choice(["Yes","No"], [0.90,0.10])
    lines = "No phone service" if phone=="No" else choice(["Yes","No"],[0.47,0.53])
    internet = choice(["DSL","Fiber optic","No"], [0.34,0.44,0.22]) if not senior else choice(["DSL","Fiber optic","No"],[0.25,0.60,0.15])
    def addon(p):
        return "No internet service" if internet=="No" else ("Yes" if random.random()<p else "No")
    sec, bak, dev = addon(0.29), addon(0.34), addon(0.34)
    tech = addon(0.29)
    stv, smv = addon(0.38 if internet=="Fiber optic" else 0.30), addon(0.39 if internet=="Fiber optic" else 0.30)
    rows_s.append((cid, phone, lines, internet, sec, bak, dev, tech, stv, smv))

    contract = choice(["Month-to-month","One year","Two year"], [0.55,0.21,0.24])
    if contract=="Month-to-month":
        tenure = min(72, max(1, int(random.expovariate(1/20))))
        if random.random()<0.003: tenure = 0
    elif contract=="One year":
        tenure = min(72, max(1, int(random.gauss(42,18))))
    else:
        tenure = min(72, max(1, int(random.gauss(57,14))))
    paperless = choice(["Yes","No"],[0.59,0.41])
    pay_w = [0.45,0.15,0.20,0.20] if contract=="Month-to-month" else [0.12,0.15,0.37,0.36]
    pay = choice(["Electronic check","Mailed check","Bank transfer (automatic)","Credit card (automatic)"], pay_w)

    m = 0.0
    if phone=="Yes": m += 20 + (5 if lines=="Yes" else 0)
    m += {"DSL":25,"Fiber optic":55,"No":0}[internet]
    for a in (sec,bak,dev,tech): m += 5 if a=="Yes" else 0
    for a in (stv,smv): m += 9 if a=="Yes" else 0
    if m == 0: m = 18.25
    m = round(max(18.25, m + random.gauss(0,2)), 2)
    total = None if tenure==0 else round(m*tenure*random.uniform(0.95,1.05), 2)
    rows_b.append((cid, tenure, contract, paperless, pay, m, total))

    # churn probability: logistic model of known Telco drivers (intercept calibrated for ~26.5%)
    z = -1.2
    z += {"Month-to-month":0.75,"One year":-0.55,"Two year":-1.75}[contract]
    z += -0.040*tenure
    z += 0.85 if internet=="Fiber optic" else (-0.25 if internet=="DSL" else -0.9)
    z += 0.55 if (tech=="No" and internet!="No") else 0
    z += 0.30 if (sec=="No" and internet!="No") else 0
    z += 0.55 if pay=="Electronic check" else 0
    z += 0.20 if paperless=="Yes" else 0
    z += 0.25 if senior else 0
    z += -0.25 if (partner=="Yes" or dependents=="Yes") else 0
    z += 0.004*(m-65)
    p = 1/(1+math.exp(-z))
    rows_l.append((cid, "Yes" if random.random()<p else "No"))

if os.path.exists(DB): os.remove(DB)
con = sqlite3.connect(DB)
con.executescript(open(os.path.join(HERE, "..", "sql", "01_schema.sql")).read())
con.executemany("INSERT INTO customers VALUES (?,?,?,?,?)", rows_c)
con.executemany("INSERT INTO services VALUES (?,?,?,?,?,?,?,?,?,?)", rows_s)
con.executemany("INSERT INTO contracts_billing VALUES (?,?,?,?,?,?,?)", rows_b)
con.executemany("INSERT INTO churn_labels VALUES (?,?)", rows_l)
con.commit(); con.execute("VACUUM"); con.close()
print("Created", DB)
