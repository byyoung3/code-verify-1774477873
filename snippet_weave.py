import json
import weave

from clawteam.team.manager import TeamManager
from clawteam.team.mailbox import MailboxManager
from clawteam.team.plan import PlanManager
from clawteam.spawn.sessions import SessionStore
from clawteam.workspace.manager import WorkspaceManager

weave.init("clawteam-openclaw")

@weave.op()
def capture_team_snapshot(team_name: str) -> dict:
    members = [m.model_dump(by_alias=True) for m in TeamManager.list_members(team_name)]
    events = [
        m.model_dump(by_alias=True, exclude_none=True)
        for m in MailboxManager(team_name).get_event_log(limit=25)
    ]
    sessions = [
        s.model_dump(by_alias=True)
        for s in SessionStore(team_name).list_sessions()
    ]
    workspaces = [
        ws.model_dump()
        for ws in WorkspaceManager().list_workspaces(team_name)
    ]
    return {
        "team": team_name,
        "members": members,
        "recent_events": events,
        "sessions": sessions,
        "workspaces": workspaces,
    }

@weave.op()
def simulate_plan_handoff(team_name: str) -> dict:
    mailbox = MailboxManager(team_name)
    plans = PlanManager(team_name, mailbox)

    plan_id = plans.submit_plan(
        agent_name="researcher",
        leader_name="leader",
        plan_content=(
            "1. Inspect repo tree\n"
            "2. Summarize team, spawn, transport, and workspace subsystems\n"
            "3. Draft notes for the drafter agent"
        ),
        summary="Architecture-first research plan",
    )

    plans.approve_plan(
        leader_name="leader",
        plan_id=plan_id,
        agent_name="researcher",
        feedback="Approved. Keep the first pass architecture-only.",
    )

    return {
        "plan_id": plan_id,
        "events_after_plan": [
            m.model_dump(by_alias=True, exclude_none=True)
            for m in mailbox.get_event_log(limit=10)
        ],
    }

if __name__ == "__main__":
    print(json.dumps(capture_team_snapshot("demo-team"), indent=2))
    print(json.dumps(simulate_plan_handoff("demo-team"), indent=2))
