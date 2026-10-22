import { randomUUID } from 'node:crypto';
import { requireAuth } from './auth.js';
import { findCourse } from './courses.js';
import { db } from './db.js';
import { json, notFound, stringField, validationError } from './errors.js';

const columns = 'id, courseId, title, deadline, status, priority';

function assignmentInput(body, userId, previousDeadline) {
  const title = stringField(body, 'title');
  const { courseId, deadline, status = 'todo', priority } = body;
  const timestamp = typeof deadline === 'string' ? Date.parse(deadline) : NaN;
  if (!title || title.length > 200 ||
      typeof courseId !== 'string' || !findCourse(userId, courseId) ||
      !Number.isFinite(timestamp) ||
      (deadline !== previousDeadline && timestamp <= Date.now()) ||
      !['todo', 'done'].includes(status) ||
      !['low', 'normal', 'high'].includes(priority)) {
    return null;
  }
  return { courseId, title, deadline: new Date(timestamp).toISOString(), status, priority };
}

function findAssignment(userId, id) {
  return db.prepare(`SELECT ${columns} FROM assignments WHERE user_id = ? AND id = ?`)
    .get(userId, id);
}

export function registerAssignmentRoutes(app) {
  app.get('/assignments', requireAuth, (req, res) => {
    const items = db.prepare(`SELECT ${columns} FROM assignments WHERE user_id = ?
      ORDER BY deadline, id`).all(req.userId);
    json(res, { items, page: 1, limit: items.length, total: items.length });
  });

  app.post('/assignments', requireAuth, (req, res) => {
    const item = assignmentInput(req.body ?? {}, req.userId);
    if (!item) return validationError(res, 'Invalid assignment data');
    const id = randomUUID();
    db.prepare(`INSERT INTO assignments (user_id, ${columns}) VALUES (?, ?, ?, ?, ?, ?, ?)`)
      .run(req.userId, id, item.courseId, item.title, item.deadline, item.status, item.priority);
    json(res, { id, ...item }, 201);
  });

  app.get('/assignments/:id', requireAuth, (req, res) => {
    const item = findAssignment(req.userId, req.params.id);
    return item ? json(res, item) : notFound(res);
  });

  app.put('/assignments/:id', requireAuth, (req, res) => {
    const current = findAssignment(req.userId, req.params.id);
    if (!current) return notFound(res);
    const item = assignmentInput({ ...current, ...req.body }, req.userId, current.deadline);
    if (!item) return validationError(res, 'Invalid assignment data');
    db.prepare(`UPDATE assignments SET courseId = ?, title = ?, deadline = ?, status = ?,
      priority = ? WHERE user_id = ? AND id = ?`)
      .run(item.courseId, item.title, item.deadline, item.status, item.priority, req.userId, current.id);
    json(res, { id: current.id, ...item });
  });

  app.delete('/assignments/:id', requireAuth, (req, res) => {
    const result = db.prepare('DELETE FROM assignments WHERE user_id = ? AND id = ?')
      .run(req.userId, req.params.id);
    return result.changes ? res.status(204).end() : notFound(res);
  });
}
