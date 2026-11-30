import pytest


def test_create_task_starts_as_todo(client):
    response = client.post("/tasks", json={"title": "Review CI"})
    assert response.status_code == 201
    task = response.json()
    assert isinstance(task["id"], int)
    assert task["title"] == "Review CI"
    assert task["status"] == "todo"


@pytest.mark.parametrize("title", ["", "x" * 121])
def test_rejects_invalid_title(client, title):
    response = client.post("/tasks", json={"title": title})
    assert response.status_code == 422
    assert client.get("/tasks").json() == []


def test_updates_task_status(client):
    created = client.post("/tasks", json={"title": "Check container logs"})
    assert created.status_code == 201
    task = created.json()
    response = client.patch(f"/tasks/{task['id']}", json={"status": "done"})
    assert response.status_code == 200
    expected = {**task, "status": "done"}
    assert response.json() == expected
    assert client.get("/tasks").json() == [expected]


def test_patch_unknown_task_returns_404(client):
    response = client.patch("/tasks/999", json={"status": "done"})
    assert response.status_code == 404
    assert response.json() == {"detail": "Task not found"}


def test_delete_task_removes_only_the_target_and_returns_empty_body(client):
    first = client.post("/tasks", json={"title": "Delete this task"})
    second = client.post("/tasks", json={"title": "Keep this task"})
    assert first.status_code == second.status_code == 201
    first_task, second_task = first.json(), second.json()
    assert client.get("/tasks").json() == [first_task, second_task]

    response = client.delete(f"/tasks/{first_task['id']}")
    assert response.status_code == 204
    assert response.content == b""
    assert client.get("/tasks").json() == [second_task]


def test_delete_unknown_task_returns_404_without_removing_existing_task(client):
    created = client.post("/tasks", json={"title": "Keep existing task"})
    assert created.status_code == 201
    task = created.json()

    response = client.delete(f"/tasks/{task['id'] + 1}")
    assert response.status_code == 404
    assert response.json() == {"detail": "Task not found"}
    assert client.get("/tasks").json() == [task]
