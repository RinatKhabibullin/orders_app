# Orders + Account Ledger

Заказы со статусами (`created/success/canceled`) и счета с балансом.
Перевод заказа в `success` списывает деньги со счёта, отмена `success`-заказа
делает обратную проводку (reversal).

## Запуск через Docker

```bash
docker compose up --build
```

```bash
docker compose run --rm app bin/rails test
docker compose run --rm app bin/rails console
docker compose down -v
```

## Как устроено

- Деньги - `bigint` в центах.
- Движение денег - в сервисах `Orders::SucceedService` / `Orders::CancelService`.
- `AccountTransaction` - append-only реестр (`charge` / `reversal`).
- Идемпотентность: переходы AASM + уникальный индекс `(order_id, kind)`.
