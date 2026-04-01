-- Tạo bảng employees
create table employees(
	id serial primary key,
	name varchar(100),
	position varchar(100),
	salary numeric(10,2)
);

-- Tạo bảng employees_log
create table employees_log (
    log_id serial primary key,
    employee_id int,
    operation varchar(10),
    old_data jsonb,
    new_data jsonb,
    change_time timestamp default current_timestamp
);

create or replace function log_employee_changes()
returns trigger as $$
begin
    if TG_OP = 'INSERT' then
        insert into employees_log(employee_id, operation, old_data, new_data)
        values (
            NEW.id,
            'INSERT',
            null,
            to_jsonb(new)
        );
        return new;

    elsif TG_OP = 'UPDATE' then
        insert into employees_log(employee_id, operation, old_data, new_data)
        values (
            NEW.id,
            'UPDATE',
            to_jsonb(old),
            to_jsonb(new)
        );
        return new;

    elsif TG_OP = 'DELETE' then
        insert into employees_log(employee_id, operation, old_data, new_data)
        values (
            OLD.id,
            'DELETE',
            to_jsonb(old),
            null
        );
        return old;
    end if;
end;
$$ language plpgsql;

create trigger trg_log_employees
after insert or update or delete
on employees
for each row
execute function log_employee_changes();

insert into employees(name, position, salary)
values ('An', 'Dev', 1000);

delete from employees
where name = 'An';

select * from employees_log;