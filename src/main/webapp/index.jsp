<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>TODO List Application</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.0/font/bootstrap-icons.css">
    <style>
        body {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 40px 20px;
            font-family: 'Inter', sans-serif;
        }
        .todo-card {
            background: white;
            border-radius: 15px;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.15);
            padding: 30px;
            max-width: 600px;
            margin: 0 auto;
        }
        .todo-header { text-align: center; margin-bottom: 30px; color: white; }
        .task-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 16px;
            background: #f8f9fa;
            border-radius: 10px;
            margin-bottom: 12px;
            border-left: 4px solid #667eea;
        }
        .task-item.completed { opacity: 0.6; }
        .task-item.completed .task-title { text-decoration: line-through; }
        .btn-add { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); border: none; color: white; border-radius: 10px; padding: 12px 24px; }
        .btn-icon { background: none; border: none; color: #667eea; font-size: 1.2rem; cursor: pointer; }
        .btn-delete { color: #dc3545; }
    </style>
</head>
<body>
    <div class="todo-header">
        <h1><i class="bi bi-check2-square"></i> My Tasks</h1>
        <p>Stay organized and productive</p>
    </div>

    <div class="todo-card">
        <div id="alertContainer"></div>
        <div class="input-group mb-4">
            <input type="text" class="form-control" id="taskInput" placeholder="Add a new task..." />
            <button class="btn btn-add" onclick="addTask()">Add</button>
        </div>

        <div id="loadingState" style="display: none; text-align: center;">
            <div class="spinner-border text-primary" role="status"></div>
        </div>

        <ul class="list-unstyled" id="tasksList"></ul>

        <div id="emptyState" style="text-align: center; color: #6c757d;">
            <p>No tasks yet. Add one to get started!</p>
        </div>
    </div>

    <div class="modal fade" id="editModal" tabindex="-1">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header"><h5>Edit Task</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
                <div class="modal-body">
                    <input type="text" class="form-control" id="editTaskInput" />
                    <div class="form-check mt-3">
                        <input class="form-check-input" type="checkbox" id="editTaskCompleted" />
                        <label class="form-check-label">Mark as completed</label>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cancel</button>
                    <button type="button" class="btn btn-primary" onclick="saveEdit()">Save</button>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    <script>
        const API_URL = '/my-webapp-project/api/tasks';
        let currentEditId = null;
        let editModal = null;

        document.addEventListener('DOMContentLoaded', () => {
            editModal = new bootstrap.Modal(document.getElementById('editModal'));
            loadTasks();
        });

        async function loadTasks() {
            document.getElementById('loadingState').style.display = 'block';
            try {
                const res = await fetch(API_URL);
                const tasks = await res.json();
                const list = document.getElementById('tasksList');
                list.innerHTML = '';
                document.getElementById('loadingState').style.display = 'none';
                
                if (tasks.length > 0) {
                    tasks.forEach(task => renderTask(task));
                    document.getElementById('emptyState').style.display = 'none';
                } else {
                    document.getElementById('emptyState').style.display = 'block';
                }
            } catch (err) { console.error(err); }
        }

        function renderTask(task) {
            const li = document.createElement('li');
            li.className = `task-item ${task.completed ? 'completed' : ''}`;
            li.id = `task-${task.id}`;
            li.innerHTML = `
                <input type="checkbox" ${task.completed ? 'checked' : ''} onchange="toggleTask(${task.id}, this.checked)" />
                <div style="flex: 1;"><p class="task-title mb-0">${task.title}</p></div>
                <div class="task-actions">
                    <button class="btn-icon" onclick="editTask(${task.id})"><i class="bi bi-pencil-fill"></i></button>
                    <button class="btn-icon btn-delete" onclick="deleteTask(${task.id})"><i class="bi bi-trash-fill"></i></button>
                </div>`;
            document.getElementById('tasksList').appendChild(li);
        }

        async function addTask() {
            const title = document.getElementById('taskInput').value.trim();
            if (!title) return;
            await fetch(API_URL, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ title, completed: false })
            });
            document.getElementById('taskInput').value = '';
            loadTasks();
        }

        async function toggleTask(id, completed) {
            await fetch(API_URL, {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ id, completed })
            });
            loadTasks();
        }

        async function editTask(id) {
            const res = await fetch(`${API_URL}/${id}`);
            const task = await res.json();
            currentEditId = task.id;
            document.getElementById('editTaskInput').value = task.title;
            document.getElementById('editTaskCompleted').checked = task.completed;
            editModal.show();
        }

        async function saveEdit() {
            const title = document.getElementById('editTaskInput').value;
            const completed = document.getElementById('editTaskCompleted').checked;
            await fetch(API_URL, {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ id: currentEditId, title, completed })
            });
            editModal.hide();
            loadTasks();
        }

        async function deleteTask(id) {
            if (confirm('Delete?')) {
                await fetch(`${API_URL}/${id}`, { method: 'DELETE' });
                loadTasks();
            }
        }
    </script>
</body>
</html>