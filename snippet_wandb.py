import time
import wandb

candidates = [
    {
        "name": "kimi_planner_deepseek_workers",
        "coordinator_model": "together/moonshotai/Kimi-K2.5",
        "worker_model": "together/deepseek-ai/DeepSeek-V3.1",
    },
    {
        "name": "glm_planner_glm_workers",
        "coordinator_model": "together/THUDM/GLM-4.7",
        "worker_model": "together/THUDM/GLM-4.7",
    },
]

results_table = wandb.Table(
    columns=[
        "candidate",
        "task_name",
        "latency_s",
        "manual_quality_score",
        "reviewer_corrections",
        "estimated_cost_usd",
        "notes",
    ]
)

for candidate in candidates:
    with wandb.init(project="clawteam-openclaw-models", config=candidate):
        start = time.time()

        # Run the same OpenClaw + ClawTeam workflow here after updating your
        # upstream OpenClaw model configuration for this candidate.
        #
        # Example process:
        # 1. set coordinator model in your OpenClaw profile
        # 2. set worker model in your OpenClaw profile
        # 3. rerun the same demo-team task
        # 4. score the final output manually or with your own evaluator

        latency_s = time.time() - start
        manual_quality_score = 4.0
        reviewer_corrections = 1
        estimated_cost_usd = 0.18

        wandb.log(
            {
                "latency_s": latency_s,
                "manual_quality_score": manual_quality_score,
                "reviewer_corrections": reviewer_corrections,
                "estimated_cost_usd": estimated_cost_usd,
            }
        )

        results_table.add_data(
            candidate["name"],
            "repo_architecture_tutorial",
            latency_s,
            manual_quality_score,
            reviewer_corrections,
            estimated_cost_usd,
            "Replace with your real session notes",
        )

wandb.init(project="clawteam-openclaw-models-summary")
wandb.log({"model_comparison": results_table})
