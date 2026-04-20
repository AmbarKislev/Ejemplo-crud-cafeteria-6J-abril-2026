import 'dart:io';

void main() async {
  print('\n🚀 BIENVENIDO AL AGENTE INTERACTIVO DE GITHUB 🚀\n');

  // 1. Preguntar por el link del repositorio
  stdout.write('📂 Ingrese el link del nuevo repositorio (ej. https://github.com/usuario/repo.git): ');
  String? repoLink = stdin.readLineSync();

  if (repoLink == null || repoLink.isEmpty) {
    print('❌ Error: El link del repositorio es obligatorio.');
    return;
  }

  // 2. Preguntar por el mensaje del commit
  stdout.write('💬 Ingrese el mensaje del commit: ');
  String? commitMessage = stdin.readLineSync();

  if (commitMessage == null || commitMessage.isEmpty) {
    print('❌ Error: El mensaje del commit es obligatorio.');
    return;
  }

  // 3. Preguntar por el nombre de la rama (default main)
  stdout.write('🌿 Ingrese el nombre de la rama (presione Enter para "main"): ');
  String? branchName = stdin.readLineSync();
  if (branchName == null || branchName.isEmpty) {
    branchName = 'main';
  }

  print('\n⚙️ Iniciando proceso de subida...\n');

  try {
    // Verificar si el directorio .git existe
    var gitDir = Directory('.git');
    if (!await gitDir.exists()) {
      print('📦 Inicializando repositorio Git...');
      await _runProcess('git', ['init']);
    }

    print('➕ Agregando archivos...');
    await _runProcess('git', ['add', '.']);

    print('📝 Creando commit...');
    await _runProcess('git', ['commit', '-m', commitMessage]);

    print('📍 Configurando rama $branchName...');
    await _runProcess('git', ['branch', '-M', branchName]);

    // Verificar si ya existe el remote origin
    print('🔗 Configurando remote origin...');
    var remoteResult = await Process.run('git', ['remote', 'add', 'origin', repoLink]);
    if (remoteResult.exitCode != 0) {
      print('ℹ️ El remote "origin" ya existe, actualizando URL...');
      await _runProcess('git', ['remote', 'set-url', 'origin', repoLink]);
    }

    print('⬆️ Subiendo a GitHub... (Esto puede requerir autenticación)');
    var pushResult = await Process.start('git', ['push', '-u', 'origin', branchName], mode: ProcessStartMode.inheritStdio);
    int exitCode = await pushResult.exitCode;

    if (exitCode == 0) {
      print('\n✅ ¡Éxito! El repositorio ha sido enviado a GitHub.');
    } else {
      print('\n⚠️ Hubo un problema al subir los cambios. Revisa los mensajes anteriores.');
    }
    
  } catch (e) {
    print('\n❌ Error durante el proceso: $e');
  }
}

Future<void> _runProcess(String cmd, List<String> args) async {
  var result = await Process.run(cmd, args);
  if (result.exitCode != 0) {
    print('❌ Error ejecutando "$cmd ${args.join(' ')}":');
    print(result.stderr);
    throw Exception('Error en comando Git');
  }
}
