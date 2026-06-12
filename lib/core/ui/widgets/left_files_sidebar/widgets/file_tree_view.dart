import 'dart:io';

import 'package:code_review_agent/core/themes/my_colors.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'tree_node.dart';

class FileTreeView extends StatefulWidget {
  final List<File> files;
  final Set<String> selectedPaths;
  final void Function(String path) onToggle;
  final void Function(String path) onFileSelectedForView;

  const FileTreeView({
    super.key,
    required this.files,
    required this.selectedPaths,
    required this.onToggle,
    required this.onFileSelectedForView,
  });

  @override
  State<FileTreeView> createState() => _FileTreeViewState();
}

class _FileTreeViewState extends State<FileTreeView> {
  late TreeNode _rootNode;

  @override
  void initState() {
    super.initState();
    _buildTree();
  }

  @override
  void didUpdateWidget(covariant FileTreeView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.files != oldWidget.files) {
      _buildTree();
    }
  }

  void _buildTree() {
    final TreeNode root = TreeNode(name: 'Root', path: '', isFile: false);

    for (final file in widget.files) {
      final normalizedPath = file.path.replaceAll('\\', '/');
      final segments = normalizedPath.split('/');
      
      TreeNode current = root;
      String currentPath = '';

      for (int i = 0; i < segments.length; i++) {
        final segment = segments[i];
        currentPath = currentPath.isEmpty ? segment : '$currentPath/$segment';
        final isFile = (i == segments.length - 1);

        TreeNode? child;
        for (var node in current.children) {
          if (node.name == segment) {
            child = node;
            break;
          }
        }

        if (child == null) {
          child = TreeNode(name: segment, path: currentPath, isFile: isFile);
          current.children.add(child);
        }
        current = child;
      }
    }

    _sortTree(root);
    setState(() {
      _rootNode = root;
    });
  }

  void _sortTree(TreeNode node) {
    node.children.sort((a, b) {
      if (a.isFile != b.isFile) {
        return a.isFile ? 1 : -1;
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    for (final child in node.children) {
      if (!child.isFile) {
        _sortTree(child);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.files.isEmpty) {
      return const Center(
        child: Text("Нет доступных файлов", style: TextStyle(color: Colors.grey, fontSize: 12)),
      );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      children: _rootNode.children.map((node) => _buildNodeWidget(node, 0)).toList(),
    );
  }

  Widget _buildNodeWidget(TreeNode node, int depth) {
    final double indent = depth * 12.0;

    bool? isSelected;
    if (node.isFile) {
      isSelected = widget.selectedPaths.contains(node.path);
    } else {
      final List<String> nestedFiles = widget.files
          .map((f) => f.path)
          .where((p) => p.startsWith('${node.path}/'))
          .toList();

      if (nestedFiles.isEmpty) {
        isSelected = false;
      } else {
        final int selectedCount = nestedFiles.where((p) => widget.selectedPaths.contains(p)).length;
        if (selectedCount == nestedFiles.length) {
          isSelected = true;
        } else if (selectedCount == 0) {
          isSelected = false;
        } else {
          isSelected = null; // Tristate
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            if (!node.isFile) {
              setState(() {
                node.isExpanded = !node.isExpanded;
              });
            } else {
              widget.onFileSelectedForView(node.path);
            }
          },
          child: Padding(
            padding: EdgeInsets.only(left: indent, top: 4.0, bottom: 4.0, right: 12.0),
            child: Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: !node.isFile
                      ? Icon(
                          node.isExpanded ? LucideIcons.chevronDown : LucideIcons.chevronRight,
                          size: 14,
                          color: Colors.grey[500],
                        )
                      : null,
                ),
                
                // Кастомный Checkbox под темную тему
                SizedBox(
                  width: 20,
                  height: 20,
                  child: Theme(
                    data: ThemeData(unselectedWidgetColor: MyColors.borderColor),
                    child: Checkbox(
                      value: isSelected,
                      tristate: !node.isFile,
                      activeColor: Colors.blueAccent,
                      checkColor: Colors.white,
                      onChanged: (bool? value) {
                        widget.onToggle(node.path);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 4),

                Icon(
                  node.isFile ? _getFileIcon(node.name) : LucideIcons.folder,
                  size: 14,
                  color: node.isFile ? _getFileColor(node.name) : const Color(0xFFE9B85B),
                ),
                const SizedBox(width: 6),

                Expanded(
                  child: Text(
                    node.name,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: node.isFile ? FontWeight.normal : FontWeight.w600,
                      color: isSelected == false ? const Color(0xFF5F627A) : Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!node.isFile && node.isExpanded)
          ...node.children.map((child) => _buildNodeWidget(child, depth + 1)).toList(),
      ],
    );
  }

  IconData _getFileIcon(String fileName) {
    if (fileName.endsWith('.dart')) return LucideIcons.fileCode;
    if (fileName.endsWith('.html')) return LucideIcons.fileType;
    if (fileName.endsWith('.yaml') || fileName.endsWith('.json')) return LucideIcons.fileSpreadsheet;
    return LucideIcons.fileText;
  }

  Color _getFileColor(String fileName) {
    if (fileName.endsWith('.dart')) return const Color(0xFF00B4D8);
    if (fileName.endsWith('.html')) return const Color(0xFFF16529);
    if (fileName.endsWith('.yaml') || fileName.endsWith('.json')) return const Color(0xFF8D99AE);
    return Colors.grey;
  }
}