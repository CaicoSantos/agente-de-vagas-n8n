create table public.vagas (
  id uuid primary key default gen_random_uuid(),
  email_id text unique not null,
  titulo text,
  empresa text,
  local text,
  link text,
  descricao text,
  salario text,
  score int check (score >= 0 and score <= 100),
  motivo text,
  status text default 'nova',
  created_at timestamptz default now()
);
