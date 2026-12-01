# DFA
Нумерация непустых строк исходной функции.
| Переменная | Def | Use |
|---|---|---|
| user_id | 1 | 5,7 |
| amount | 1 | 3,6 |
| db_connection | 1 | нет |
| log_entry | 2,8 | 10 |
| status | 4 | 8,11 |
| balance | 5 | 6 |
| new_balance | 6 | 7 |
| file | 9 | 10 |

При amount <= 0 status не определён: UnboundLocalError в строке 8. Первое присваивание log_entry перезаписывается без чтения. Файл не закрывается явно: утечка ресурса.
