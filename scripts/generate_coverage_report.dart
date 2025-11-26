import 'dart:io';

void main() async {
  final coverageFile = File('coverage/lcov.info');
  if (!await coverageFile.exists()) {
    print('Error: coverage/lcov.info not found. Run "flutter test --coverage" first.');
    exit(1);
  }

  final content = await coverageFile.readAsString();
  final lines = content.split('\n');

  final Map<String, FileCoverage> files = {};
  String? currentFile;
  int totalLines = 0;
  int totalHits = 0;

  for (var line in lines) {
    if (line.startsWith('SF:')) {
      currentFile = line.substring(3);
      files[currentFile] = FileCoverage(currentFile);
    } else if (line.startsWith('LF:')) {
      final linesFound = int.tryParse(line.substring(3)) ?? 0;
      if (currentFile != null) {
        files[currentFile]!.linesFound = linesFound;
        totalLines += linesFound;
      }
    } else if (line.startsWith('LH:')) {
      final linesHit = int.tryParse(line.substring(3)) ?? 0;
      if (currentFile != null) {
        files[currentFile]!.linesHit = linesHit;
        totalHits += linesHit;
      }
    }
  }

  // Generate HTML report
  final html = generateHTML(files, totalLines, totalHits);
  final outputFile = File('coverage/coverage_report.html');
  await outputFile.writeAsString(html);
  
  print('Coverage report generated: coverage/coverage_report.html');
  print('Open it in your browser to view and screenshot.');
  print('\nSummary:');
  print('Total Lines: $totalLines');
  print('Lines Hit: $totalHits');
  print('Coverage: ${((totalHits / totalLines) * 100).toStringAsFixed(2)}%');
}

String generateHTML(Map<String, FileCoverage> files, int totalLines, int totalHits) {
  final coveragePercent = totalLines > 0 ? (totalHits / totalLines) * 100 : 0.0;
  final coverageColor = coveragePercent >= 80 
      ? '#4CAF50' 
      : coveragePercent >= 60 
          ? '#FF9800' 
          : '#F44336';

  final buffer = StringBuffer();
  buffer.writeln('<!DOCTYPE html>');
  buffer.writeln('<html><head>');
  buffer.writeln('<meta charset="UTF-8">');
  buffer.writeln('<title>YaBike Test Coverage Report</title>');
  buffer.writeln('''
    <style>
      body {
        font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
        margin: 0;
        padding: 20px;
        background: #E8F5E9;
      }
      .container {
        max-width: 1200px;
        margin: 0 auto;
        background: white;
        padding: 30px;
        border-radius: 8px;
        box-shadow: 0 2px 4px rgba(0,0,0,0.1);
      }
      h1 {
        color: #2E7D32;
        margin-bottom: 10px;
      }
      h2 {
        color: #388E3C;
      }
      .summary {
        background: linear-gradient(135deg, #66BB6A 0%, #4CAF50 100%);
        color: white;
        padding: 30px;
        border-radius: 8px;
        margin-bottom: 30px;
      }
      .summary-stats {
        display: flex;
        gap: 30px;
        margin-top: 20px;
      }
      .stat {
        flex: 1;
      }
      .stat-value {
        font-size: 48px;
        font-weight: bold;
        margin-bottom: 5px;
      }
      .stat-label {
        font-size: 14px;
        opacity: 0.9;
      }
      .coverage-bar {
        width: 100%;
        height: 30px;
        background: #C8E6C9;
        border-radius: 15px;
        overflow: hidden;
        margin-top: 20px;
      }
      .coverage-fill {
        height: 100%;
        background: $coverageColor;
        transition: width 0.3s;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-weight: bold;
      }
      table {
        width: 100%;
        border-collapse: collapse;
        margin-top: 20px;
      }
      th {
        background: #E8F5E9;
        padding: 12px;
        text-align: left;
        font-weight: 600;
        color: #2E7D32;
        border-bottom: 2px solid #66BB6A;
      }
      td {
        padding: 12px;
        border-bottom: 1px solid #dee2e6;
      }
      tr:hover {
        background: #F1F8E9;
      }
      .file-name {
        font-family: 'Monaco', 'Courier New', monospace;
        font-size: 13px;
        color: #333;
      }
      .coverage-cell {
        font-weight: 600;
      }
      .coverage-high { color: #2E7D32; }
      .coverage-medium { color: #F57C00; }
      .coverage-low { color: #C62828; }
      .footer {
        margin-top: 30px;
        text-align: center;
        color: #666;
        font-size: 12px;
      }
    </style>
  ''');
  buffer.writeln('</head><body>');
  buffer.writeln('<div class="container">');
  buffer.writeln('<h1>YaBike Test Coverage Report</h1>');
  
  // Summary section
  buffer.writeln('<div class="summary">');
  buffer.writeln('<h2 style="margin-top: 0;">Coverage Summary</h2>');
  buffer.writeln('<div class="summary-stats">');
  buffer.writeln('<div class="stat"><div class="stat-value">$totalLines</div><div class="stat-label">Total Lines</div></div>');
  buffer.writeln('<div class="stat"><div class="stat-value">$totalHits</div><div class="stat-label">Lines Covered</div></div>');
  buffer.writeln('<div class="stat"><div class="stat-value">${coveragePercent.toStringAsFixed(2)}%</div><div class="stat-label">Coverage</div></div>');
  buffer.writeln('</div>');
  buffer.writeln('<div class="coverage-bar">');
  buffer.writeln('<div class="coverage-fill" style="width: ${coveragePercent}%">${coveragePercent.toStringAsFixed(2)}%</div>');
  buffer.writeln('</div>');
  buffer.writeln('</div>');

  // Files table
  buffer.writeln('<h2>File Coverage Details</h2>');
  buffer.writeln('<table>');
  buffer.writeln('<thead><tr>');
  buffer.writeln('<th>File</th>');
  buffer.writeln('<th>Lines Found</th>');
  buffer.writeln('<th>Lines Hit</th>');
  buffer.writeln('<th>Coverage</th>');
  buffer.writeln('</tr></thead>');
  buffer.writeln('<tbody>');

  final sortedFiles = files.values.toList()
    ..sort((a, b) => b.coverage.compareTo(a.coverage));

  for (var file in sortedFiles) {
    if (file.linesFound == 0) continue;
    
    final fileCoverage = file.coverage;
    final coverageClass = fileCoverage >= 80 
        ? 'coverage-high' 
        : fileCoverage >= 60 
            ? 'coverage-medium' 
            : 'coverage-low';

    buffer.writeln('<tr>');
    buffer.writeln('<td class="file-name">${file.fileName}</td>');
    buffer.writeln('<td>${file.linesFound}</td>');
    buffer.writeln('<td>${file.linesHit}</td>');
    buffer.writeln('<td class="coverage-cell $coverageClass">${fileCoverage.toStringAsFixed(2)}%</td>');
    buffer.writeln('</tr>');
  }

  buffer.writeln('</tbody></table>');
  buffer.writeln('<div class="footer">Generated on ${DateTime.now().toString()}</div>');
  buffer.writeln('</div></body></html>');

  return buffer.toString();
}

class FileCoverage {
  final String fileName;
  int linesFound = 0;
  int linesHit = 0;

  FileCoverage(this.fileName);

  double get coverage {
    if (linesFound == 0) return 0.0;
    return (linesHit / linesFound) * 100;
  }
}

