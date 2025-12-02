import streamlit as st
import pandas as pd
import joblib
import os
import torch
import numpy as np
from datetime import datetime
import plotly.graph_objects as go
import plotly.figure_factory as ff
from transformers import RobertaTokenizer, RobertaModel, logging as hf_logging
from sklearn.metrics.pairwise import cosine_similarity

# 로그 차단
hf_logging.set_verbosity_error()

# ---------------------------------------------------------
# 1. 설정 및 모델/데이터 로딩
# ---------------------------------------------------------
st.set_page_config(page_title="Open Source Guard", layout="wide")


@st.cache_resource
def load_system():
    # 경로 설정
    BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    DATA_PATH = os.path.join(BASE_DIR, "data", "commits.csv")

    # 모델 경로
    paths = {
        "time": os.path.join(BASE_DIR, "model_time.pkl"),
        "style": os.path.join(BASE_DIR, "model_style.pkl"),
        "matrix": os.path.join(BASE_DIR, "model_style_matrix.pkl"),
        "code": os.path.join(BASE_DIR, "model_code.pkl"),
    }

    try:
        # 모델 로드
        models = {
            "time": joblib.load(paths["time"]),
            "vectorizer": joblib.load(paths["style"]),
            "matrix": joblib.load(paths["matrix"]),
            "clf_code": joblib.load(paths["code"]),
        }

        # CodeBERT (GPU/CPU)
        device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
        tokenizer = RobertaTokenizer.from_pretrained("microsoft/codebert-base")
        bert_model = RobertaModel.from_pretrained("microsoft/codebert-base")
        bert_model.to(device)

        # [핵심] 정상 데이터(Training Data) 로드 및 점수 미리 계산
        # 대시보드 켤 때 한 번만 계산해서 '정상 분포'를 만듭니다.
        df_normal = pd.read_csv(DATA_PATH)
        normal_scores = {"time": [], "style": [], "code": []}

        # 1. Time Normal Scores
        df_normal["date"] = pd.to_datetime(df_normal["date"])
        time_features = (
            df_normal["date"].apply(lambda x: [x.hour, x.weekday()]).tolist()
        )
        normal_scores["time"] = models["time"].decision_function(time_features)

        # 2. Style Normal Scores
        # (TF-IDF Matrix 자체가 이미 학습 데이터의 벡터이므로, 자기 자신과의 유사도를 구하면 됨)
        # 하지만 시각화를 위해 각각 계산해봅니다.
        vecs = models["vectorizer"].transform(df_normal["message"].fillna(""))
        sims = cosine_similarity(vecs, models["matrix"])
        # 각 메시지별로 '기존 데이터베이스에서 가장 비슷한 문장(자기 자신 제외)'을 찾아야 하지만
        # 여기선 간단히 max 유사도를 씁니다. (본인이니 1.0이 많이 나오겠지만 분포 확인용)
        normal_scores["style"] = sims.max(axis=1)

        # 3. Code Normal Scores (시간이 좀 걸리지만 GPU면 금방 됨)
        # 데이터가 많으면 로딩 오래 걸리니 50개까지만 샘플링
        from detector_code import get_code_embedding

        sample_codes = df_normal["code_diff"].head(50).fillna("")  # 샘플링
        code_score_list = []
        for code in sample_codes:
            if len(code) > 0:
                emb = get_code_embedding(code, tokenizer, bert_model, device)
                score = models["clf_code"].decision_function([emb])[0]
                code_score_list.append(score)
        normal_scores["code"] = np.array(code_score_list)

        return models, tokenizer, bert_model, device, normal_scores

    except Exception as e:
        st.error(f"시스템 로딩 실패: {e}")
        return None, None, None, None, None


# ---------------------------------------------------------
# 2. UI 레이아웃
# ---------------------------------------------------------
st.title("🛡️ Open Source Guard Control Center")
st.markdown("### 다중 모달(Multi-modal) 기반 기여자 행위 검증 시스템")

# 사이드바
st.sidebar.header("Settings")
threshold = st.sidebar.slider("Style Threshold (민감도)", 0.0, 1.0, 0.4)

# 시스템 로딩 (캐싱됨)
models, tokenizer, bert_model, device, normal_scores = load_system()

if models:
    st.sidebar.success(f"System Online ({device})")
    st.sidebar.info(f"학습된 정상 데이터 수: {len(normal_scores['time'])}개")
else:
    st.stop()

# ---------------------------------------------------------
# 3. 시뮬레이션 입력
# ---------------------------------------------------------
col_input, col_result = st.columns([1, 1.2])

with col_input:
    st.subheader("📝 New Commit Simulation")
    commit_date = st.date_input("Commit Date", datetime.now())
    commit_time = st.time_input("Commit Time", datetime.now().time())
    commit_msg = st.text_area("Commit Message", "Fixed typo in jail configuration")

    code_examples = {
        "Normal (Config Fix)": "if self.enabled:\n    return self.process_filter()",
        "Anomaly (System Command)": "import os\nos.system('rm -rf /')",
        "Anomaly (Obfuscated)": "eval(base64.b64decode('...'))",
    }
    code_choice = st.selectbox("Code Snippet Example", list(code_examples.keys()))
    commit_code = st.text_area("Code Diff", code_examples[code_choice], height=150)

    analyze_btn = st.button("🔍 Analyze Commit", type="primary")

# ---------------------------------------------------------
# 4. 분석 및 시각화
# ---------------------------------------------------------
if analyze_btn:
    from detector_code import get_code_embedding

    # (1) 점수 계산
    dt = datetime.combine(commit_date, commit_time)
    current_time_score = models["time"].decision_function([[dt.hour, dt.weekday()]])[0]

    msg_vec = models["vectorizer"].transform([commit_msg])
    current_style_score = cosine_similarity(msg_vec, models["matrix"]).max()

    code_vec = get_code_embedding(commit_code, tokenizer, bert_model, device)
    current_code_score = models["clf_code"].decision_function([code_vec])[0]

    # (2) 판정
    is_time_anomaly = current_time_score < 0
    is_style_anomaly = current_style_score < threshold
    is_code_anomaly = current_code_score < 0

    risks = []
    if is_time_anomaly:
        risks.append("Time")
    if is_style_anomaly:
        risks.append("Style")
    if is_code_anomaly:
        risks.append("Code")

    # (3) 결과 화면
    with col_result:
        st.subheader("📊 Analysis Result")

        # 등급 배지
        if len(risks) >= 2:
            st.error(f"🚨 CRITICAL ALERT (Risks: {', '.join(risks)})")
        elif len(risks) == 1:
            st.warning(f"⚠️ WARNING (Risk: {', '.join(risks)})")
        else:
            st.success(f"✅ PASSED (Normal Contributor)")

        # -----------------------------------------------------
        # [NEW] 분포 비교 그래프 그리기 함수
        # -----------------------------------------------------
        def plot_distribution(
            title, normal_data, current_val, threshold_val=None, is_anomaly=False
        ):
            fig = go.Figure()

            # 1. 정상 분포 (Histogram)
            fig.add_trace(
                go.Histogram(
                    x=normal_data,
                    name="Normal History",
                    marker_color="lightgray",
                    opacity=0.7,
                    nbinsx=20,
                )
            )

            # 2. 현재 점수 (Vertical Line & Marker)
            color = "red" if is_anomaly else "blue"
            status = "ANOMALY" if is_anomaly else "NORMAL"

            fig.add_vline(
                x=current_val, line_width=4, line_dash="dash", line_color=color
            )
            fig.add_annotation(
                x=current_val,
                y=0,
                text=f"Current: {current_val:.3f}<br>({status})",
                showarrow=True,
                arrowhead=2,
                ax=0,
                ay=-40,
                bgcolor=color,
                font=dict(color="white"),
            )

            # 3. 임계값 (Threshold) 표시 (있을 경우만)
            if threshold_val is not None:
                fig.add_vline(x=threshold_val, line_width=2, line_color="black")
                fig.add_annotation(
                    x=threshold_val, y=0.5, text="Threshold", textangle=-90
                )

            fig.update_layout(
                title=title,
                xaxis_title="Score",
                yaxis_title="Count",
                height=200,
                margin=dict(l=20, r=20, t=40, b=20),
                showlegend=True,
            )
            return fig

        # 그래프 3개 출력
        st.plotly_chart(
            plot_distribution(
                "Time Anomaly Score Distribution",
                normal_scores["time"],
                current_time_score,
                threshold_val=0.0,
                is_anomaly=is_time_anomaly,
            ),
            use_container_width=True,
        )

        st.plotly_chart(
            plot_distribution(
                "Linguistic Style Similarity Distribution",
                normal_scores["style"],
                current_style_score,
                threshold_val=threshold,
                is_anomaly=is_style_anomaly,
            ),
            use_container_width=True,
        )

        st.plotly_chart(
            plot_distribution(
                "Code Style (CodeBERT) Score Distribution",
                normal_scores["code"],
                current_code_score,
                threshold_val=0.0,
                is_anomaly=is_code_anomaly,
            ),
            use_container_width=True,
        )
