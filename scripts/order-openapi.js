import { readFileSync, writeFileSync } from 'fs';
import { parseDocument } from 'yaml';

// The emitter sorts paths alphabetically. Keep the course list and detail first
// among Courses operations, preserving the original YAML formatting.
function moveBeforeFirstCourse(source, operationId) {
  const document = parseDocument(source);
  if (document.errors.length) {
    throw new Error(`Cannot order OpenAPI operations: ${document.errors[0].message}`);
  }
  const paths = document.get('paths');
  if (!paths) return source;

  const operationIndex = paths.items.findIndex(
    (entry) => entry.value.get('get')?.get('operationId') === operationId,
  );
  const firstCourseIndex = paths.items.findIndex((entry) =>
    entry.value.items.some((operation) =>
      operation.value.get?.('tags')?.items.some((tag) => tag.value === 'Courses'),
    ),
  );
  if (operationIndex < 0 || firstCourseIndex < 0 || operationIndex <= firstCourseIndex) return source;

  const lineStart = (index) => source.lastIndexOf('\n', paths.items[index].key.range[0]) + 1;
  const start = lineStart(operationIndex);
  const end = operationIndex + 1 < paths.items.length
    ? lineStart(operationIndex + 1)
    : paths.items[operationIndex].value.range[2];
  const insertion = lineStart(firstCourseIndex);
  return source.slice(0, insertion)
    + source.slice(start, end)
    + source.slice(insertion, start)
    + source.slice(end);
}

export function orderOpenApiOperations(filePath) {
  const source = readFileSync(filePath, 'utf8');
  const withDetailFirst = moveBeforeFirstCourse(source, 'CoursesV2_getCourse');
  const reordered = moveBeforeFirstCourse(withDetailFirst, 'CoursesV2_getCourses');
  if (reordered !== source) writeFileSync(filePath, reordered);
}
