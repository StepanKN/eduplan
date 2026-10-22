import { randomUUID } from 'node:crypto';
import { requireAuth } from './auth.js';
import { db } from './db.js';
import { apiError, json, notFound, stringField, validationError } from './errors.js';

const columns = 'id, name, teacher, room, weekday, startTime';

function courseInput(body) {
  const name = stringField(body, 'name');
  const teacher = stringField(body, 'teacher');
  const room = stringField(body, 'room');
  const { weekday, startTime } = body;
  if ([name, teacher, room].some(value => !value || value.length > 200) ||
      !Number.isInteger(weekday) || weekday < 1 || weekday > 7 ||
      typeof startTime !== 'string' || !/^([01]\d|2[0-3]):[0-5]\d$/.test(startTime)) {
    return null;
  }
  return { name, teacher, room, weekday, startTime };
}

export function findCourse(userId, id) {
  return db.prepare(`SELECT ${columns} FROM courses WHERE user_id = ? AND id = ?`)
    .get(userId, id);
}

export function registerCourseRoutes(app) {
  app.get('/courses', requireAuth, (req, res) => {
    const items = db.prepare(`SELECT ${columns} FROM courses WHERE user_id = ?
      ORDER BY weekday, startTime, name, id`).all(req.userId);
    json(res, { items, page: 1, limit: items.length, total: items.length });
  });

  app.post('/courses', requireAuth, (req, res) => {
    const course = courseInput(req.body ?? {});
    if (!course) return validationError(res, 'Invalid course data');
    const id = randomUUID();
    db.prepare(`INSERT INTO courses (user_id, ${columns}) VALUES (?, ?, ?, ?, ?, ?, ?)`)
      .run(req.userId, id, course.name, course.teacher, course.room, course.weekday, course.startTime);
    json(res, { id, ...course }, 201);
  });

  app.get('/courses/:id', requireAuth, (req, res) => {
    const course = findCourse(req.userId, req.params.id);
    return course ? json(res, course) : notFound(res);
  });

  app.put('/courses/:id', requireAuth, (req, res) => {
    const current = findCourse(req.userId, req.params.id);
    if (!current) return notFound(res);
    const course = courseInput({ ...current, ...req.body });
    if (!course) return validationError(res, 'Invalid course data');
    db.prepare(`UPDATE courses SET name = ?, teacher = ?, room = ?, weekday = ?, startTime = ?
      WHERE user_id = ? AND id = ?`)
      .run(course.name, course.teacher, course.room, course.weekday, course.startTime, req.userId, current.id);
    json(res, { id: current.id, ...course });
  });

  app.delete('/courses/:id', requireAuth, (req, res) => {
    if (db.prepare('SELECT 1 FROM assignments WHERE user_id = ? AND courseId = ?')
      .get(req.userId, req.params.id)) {
      return apiError(res, 409, 'CONFLICT', 'Course has assignments');
    }
    const result = db.prepare('DELETE FROM courses WHERE user_id = ? AND id = ?')
      .run(req.userId, req.params.id);
    return result.changes ? res.status(204).end() : notFound(res);
  });
}
