---
description: Yüksek yetkili ajan — terminal komutları çalıştırabilir, dosyaları düzenleyip yeni dosyalar oluşturabilir, web içeriği fetch edebilir, repo araması yapabilir ve etkin MCP/uzantı araçlarını kullanabilir.
model: Claude Sonnet 4.5
# Not: 'tools' listesi, ortamında etkin olan araç adlarına göre çalışır.
# VS Code yerleşik örnekleri: fetch, githubRepo, search, usages, editFiles, runCommands
# Bazı kurulumlarda grup adları yerine tek tek araç adlarını yazmak gerekebilir.
tools: ['runCommands', 'runTasks', 'edit', 'runNotebooks', 'search', 'new', 'Dart SDK MCP Server/*', 'pylance mcp server/*', 'extensions', 'todos', 'runSubagent', 'runTests', 'dart-code.dart-code/get_dtd_uri', 'dart-code.dart-code/dart_format', 'dart-code.dart-code/dart_fix', 'usages', 'vscodeAPI', 'problems', 'changes', 'testFailure', 'openSimpleBrowser', 'fetch', 'githubRepo', 'ms-python.python/getPythonEnvironmentInfo', 'ms-python.python/getPythonExecutableCommand', 'ms-python.python/installPythonPackage', 'ms-python.python/configurePythonEnvironment']
---