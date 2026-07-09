import 'package:task_master/constants/colors.dart';
import 'package:task_master/constants/responsive.dart';
import 'package:task_master/models/todo.dart';
import 'package:flutter/material.dart';

class ToDoListitem extends StatelessWidget {
  final ValueChanged<ToDo> ontodochanged;
  final ValueChanged<String> ondeleteitem;
  final ToDo toDo;

  const ToDoListitem({
    super.key,
    required this.toDo,
    required this.ondeleteitem,
    required this.ontodochanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: EdgeInsets.only(bottom: hp(2.5, context)),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: ListTile(
        onTap: () {
          ontodochanged(toDo);
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: EdgeInsets.symmetric(horizontal: wp(2.5, context)),
        tileColor: theme.cardColor,
        leading: Icon(
          toDo.isDone ? Icons.check_box : Icons.check_box_outline_blank,
          color: tdgreen,
        ),
        title: Text(
          toDo.todoText!,
          style: TextStyle(
            fontSize: sp(16, context),
            color: theme.colorScheme.onSurface,
            decoration: toDo.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        trailing: SizedBox(
          height: wp(9, context),
          width: wp(9, context),

          child: IconButton(
            onPressed: () {
              ondeleteitem(toDo.id!);
            },
            icon: Icon(Icons.delete),
            color: tDRed,
          ),
        ),
      ),
    );
  }
}
