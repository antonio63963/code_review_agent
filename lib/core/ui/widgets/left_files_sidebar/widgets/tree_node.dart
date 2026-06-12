class TreeNode {
  final String name;
  final String path;
  final bool isFile;
  final List<TreeNode> children;
  bool isExpanded;

  TreeNode({
    required this.name,
    required this.path,
    required this.isFile,
    List<TreeNode>? children,
    this.isExpanded = true,
  }) : children = children ?? [];
}