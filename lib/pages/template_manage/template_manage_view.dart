import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_swipe_action_cell/core/cell.dart';

import 'template_manage_logic.dart';

class TemplateManagePage extends GetView<TemplateManageLogic> {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<TemplateManageLogic>(builder: (_) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Template Management'),
          backgroundColor: controller.priColor.value,
          actions: [
            IconButton(
              icon: const Icon(Icons.add, color: Colors.white),
              onPressed: () {
                controller.showAddTemplateDialog();
              },
            ),
          ],
        ),
        body: Obx(() {
          if (controller.templates.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.description,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No custom templates',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to create your first template',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      controller.showAddTemplateDialog();
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Create Template'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: controller.priColor.value,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Built-in Templates Section
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey[100],
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.grey[700], size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Built-in Templates (Read-only)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 8),
                  itemCount: controller.builtInTemplates.length + controller.templates.length,
                  itemBuilder: (context, index) {
                    if (index < controller.builtInTemplates.length) {
                      // Built-in template
                      final template = controller.builtInTemplates[index];
                      return _buildTemplateItem(
                        template.name,
                        template.items,
                        isBuiltIn: true,
                        onTap: () {
                          controller.useTemplate(template);
                        },
                      );
                    } else {
                      // Custom template
                      final template = controller.templates[index - controller.builtInTemplates.length];
                      return SwipeActionCell(
                        key: ValueKey('custom_${template.id}'),
                        trailingActions: <SwipeAction>[
                          SwipeAction(
                            title: "Edit",
                            onTap: (CompletionHandler handler) async {
                              handler(false);
                              controller.editTemplate(template);
                            },
                            color: Colors.blue,
                          ),
                          SwipeAction(
                            performsFirstActionWithFullSwipe: true,
                            title: "Delete",
                            onTap: (CompletionHandler handler) async {
                              await controller.deleteTemplate(template.id!);
                              handler(true);
                            },
                            color: Colors.red,
                          ),
                        ],
                        child: _buildTemplateItem(
                          template.name,
                          template.items,
                          isBuiltIn: false,
                          onTap: () {
                            controller.useTemplate(template);
                          },
                          onEdit: () {
                            controller.editTemplate(template);
                          },
                        ),
                      );
                    }
                  },
                ),
              ),
            ],
          );
        }),
      );
    });
  }

  Widget _buildTemplateItem(
    String name,
    List<String> items, {
    required bool isBuiltIn,
    required VoidCallback onTap,
    VoidCallback? onEdit,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isBuiltIn ? Colors.grey[300]! : controller.priColor.value.withOpacity(0.3),
            width: isBuiltIn ? 1 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isBuiltIn ? Colors.grey[700] : controller.priColor.value,
                        ),
                      ),
                      if (isBuiltIn) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'Built-in',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (!isBuiltIn && onEdit != null)
                  IconButton(
                    icon: Icon(Icons.edit, color: controller.priColor.value, size: 20),
                    onPressed: onEdit,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items.take(6).map((item) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: (isBuiltIn ? Colors.grey[100] : controller.priColor.value.withOpacity(0.1)),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: (isBuiltIn ? Colors.grey[300]! : controller.priColor.value.withOpacity(0.3)),
                    ),
                  ),
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 12,
                      color: isBuiltIn ? Colors.grey[700] : controller.priColor.value,
                    ),
                  ),
                );
              }).toList(),
            ),
            if (items.length > 6)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '+ ${items.length - 6} more items',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.list, size: 14, color: Colors.grey[500]),
                const SizedBox(width: 4),
                Text(
                  '${items.length} items',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const Spacer(),
                if (!isBuiltIn)
                  Text(
                    'Tap to use, swipe to manage',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

