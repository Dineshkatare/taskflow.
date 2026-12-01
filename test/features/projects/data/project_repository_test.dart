import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/projects/data/project_repository.dart';

import '../../../helpers/test_data.dart';

void main() {
  test('creates projects with trimmed text, id and creation time', () async {
    final repository = LocalProjectRepository(testStore());

    final created = await repository.createProject(
      name: '  Launch  ',
      description: ' Go live ',
    );

    expect(created.id, 'id-1');
    expect(created.name, 'Launch');
    expect(created.description, 'Go live');
    expect(created.createdAt, fixedNow);
    expect(await repository.fetchProjects(), [created]);
  });

  test('lists projects oldest first', () async {
    final repository = LocalProjectRepository(
      testStore(
        projects: [
          project('new', createdOffset: 0),
          project('old', createdOffset: -5),
        ],
      ),
    );

    final projects = await repository.fetchProjects();

    expect(projects.map((p) => p.id), ['old', 'new']);
  });

  test('updates a project', () async {
    final repository =
        LocalProjectRepository(testStore(projects: [project('p1')]));

    await repository.updateProject(
      project('p1').copyWith(name: 'Renamed '),
    );

    expect((await repository.fetchProjects()).single.name, 'Renamed');
  });

  test('refuses to update a project that does not exist', () {
    final repository = LocalProjectRepository(testStore());

    expect(
      () => repository.updateProject(project('missing')),
      throwsStateError,
    );
  });

  test('deleting a project also deletes its tasks', () async {
    final store = testStore(
      projects: [project('p1'), project('p2')],
      tasks: [
        task('a', projectId: 'p1'),
        task('b', projectId: 'p2'),
      ],
    );
    final repository = LocalProjectRepository(store);

    await repository.deleteProject('p1');

    expect(store.projects.keys, ['p2']);
    expect(store.tasks.keys, ['b']);
  });
}
