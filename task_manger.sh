#!/bin/bash

# دالة إضافة مهمة جديدة
add_task() {
    echo "Enter task title:"
    read title
    
    # التحقق من أن العنوان غير فارغ
     if [[ -z "$title" || ! "$title" =~ ^[a-zA-Z0-9\ ]+$ ]]; then
        echo "Invalid title! Only letters, numbers, and spaces allowed."
        return
    fi 

    echo "Enter priority (high, medium, low):"
    read priority

    # التحقق من أن الأولوية صحيحة
    if [[ ! "$priority" =~ ^(high|medium|low)$ ]]; then
        echo "Invalid priority. It should be 'high', 'medium' or 'low'."
        return
    fi

    echo "Enter due date (YYYY-MM-DD):"
    read due_date

    # التحقق من أن التاريخ في صيغة صحيحة
    if [[ ! "$due_date" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
o        echo "Invalid date format! Use YYYY-MM-DD."
        return
    fi 
   if ! date -d "$due_date" "+%Y-%m-%d" >/dev/null 2>&1; then
    echo "Invalid date! This day doesn't exist."
    return
fi
          
    # توليد ID فريد
    id=$(($(tail -n 1 tasks.txt | cut -d',' -f1) + 1))

    # إضافة المهمة إلى الملف
    echo "$id,$title,$priority,$due_date,pending" >> tasks.txt
    echo "Task added successfully!"
}
list_tasks() {
    echo "Do you want to filter by status (y/n)?"
    read filter_status
    if [[ "$filter_status" == "y" ]]; then
        echo "Enter status (pending, in-progress, done):"
        read status_filter
        # عرض المهام حسب الحالة
        grep ",$status_filter$" tasks.txt | awk -F, '{printf "%-5s %-20s %-10s %-12s %-10s\n", $1, $2, $3, $4, $5}'
    else
        # عرض جميع المهام
        awk -F, '{printf "%-5s %-20s %-10s %-12s %-10s\n", $1, $2, $3, $4, $5}' tasks.txt
    fi
}

update_task() {
    echo "Enter the ID of the task to update:"
    read task_id

    # التحقق من وجود المهمة في الملف
    task=$(grep "^$task_id," tasks.txt)
    if [[ -z "$task" ]]; then
        echo "Task with ID $task_id does not exist!"
        return
    fi

    echo "What would you like to update? (1: Title, 2: Priority, 3: Due Date, 4: Status)"
    read choice

    case $choice in
        1)
            echo "Enter new title:"
            read new_title
            sed -i "s/^$task_id,[^,]*,/$task_id,$new_title,/" tasks.txt
            ;;
        2)
            echo "Enter new priority (high, medium, low):"
            read new_priority
            sed -i "s/^$task_id,[^,]*,[^,]*,/$task_id,$new_priority,/" tasks.txt
            ;;
        3)
            echo "Enter new due date (YYYY-MM-DD):"
            read new_due_date
            sed -i "s/^$task_id,[^,]*,[^,]*,[^,]*,/$task_id,$new_due_date,/" tasks.txt
            ;;
        4)
            echo "Enter new status (pending, in-progress, done):"
            read new_status
            sed -i "s/^$task_id,[^,]*,[^,]*,[^,]*,/$task_id,$new_status/" tasks.txt
            ;;
        *)
            echo "Invalid option!"
            ;;
    esac

    echo "Task updated successfully!"
}


delete_task() {
    echo "Enter the ID of the task to delete:"
    read task_id

    # التحقق من وجود المهمة في الملف
    task=$(grep "^$task_id," tasks.txt)
    if [[ -z "$task" ]]; then
        echo "Task with ID $task_id does not exist!"
        return
    fi

    echo "Are you sure you want to delete task $task_id? (y/n)"
    read confirmation
    if [[ "$confirmation" == "y" ]]; then
        # حذف المهمة من الملف
        sed -i "/^$task_id,/d" tasks.txt
        echo "Task deleted successfully!"
    else
        echo "Task deletion canceled."
    fi
}
# يمكنك إضافة دوال أخرى هنا مثل `list_tasks`, `update_task`, `delete_task`, إلخ.

# هذا هو المكان الذي يمكنك فيه تشغيل القائمة الرئيسية
main_menu() {
    while true; do
        echo "Task Manager Menu"
        echo "1. Add Task"
        echo "2. List Tasks"
        echo "3. Update Task"
        echo "4. Delete Task"
        echo "5. Exit"
        read -p "Select an option: " choice

        case $choice in
            1) add_task ;;
            2) list_tasks ;;
            3) update_task ;;
            4) delete_task ;;
            5) exit 0 ;;
            *) echo "Invalid option!" ;;
        esac
    done
}

# تشغيل القائمة الرئيسية
main_menu
