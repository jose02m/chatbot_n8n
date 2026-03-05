-- WARNING: This schema is for context only and is not meant to be run.
-- Table order and constraints may not be valid for execution.

CREATE TABLE public.audit_logs (
  id bigint GENERATED ALWAYS AS IDENTITY NOT NULL,
  created_at timestamp with time zone NOT NULL DEFAULT now(),
  user_id text,
  option_selected text,
  verification_code integer,
  validation_result text,
  event_type text,
  details jsonb,
  CONSTRAINT audit_logs_pkey PRIMARY KEY (id)
);
CREATE TABLE public.products (
  id integer NOT NULL,
  title text,
  price numeric,
  category text,
  description text,
  description_vector USER-DEFINED,
  fecha_insercion timestamp with time zone DEFAULT now(),
  CONSTRAINT products_pkey PRIMARY KEY (id)
);

create function match_products(
  query_embedding vector(1536),
  match_count int default 20,
  min_similarity float default 0.25
)
returns table (
  id int,
  title text,
  price numeric,
  category text,
  description text,
  similarity float
)
language sql stable
as $$
  select
    p.id,
    p.title,
    p.price,
    p.category,
    p.description,
    1 - (p.description_vector <=> query_embedding) as similarity
  from products p
  where p.description_vector is not null
    and (1 - (p.description_vector <=> query_embedding)) >= min_similarity
  order by p.description_vector <=> query_embedding
  limit match_count;
$$;

CREATE TABLE public.reports (
  token text NOT NULL,
  user_id text,
  query_text text NOT NULL,
  created_at timestamp with time zone DEFAULT now(),
  CONSTRAINT reports_pkey PRIMARY KEY (token)
);
CREATE TABLE public.sessions (
  user_id text NOT NULL,
  email text UNIQUE,
  verified boolean DEFAULT false,
  verification_code integer,
  session_active boolean DEFAULT true,
  locked boolean DEFAULT false,
  stage text DEFAULT 'AWAITING_EMAIL'::text,
  created_at timestamp with time zone DEFAULT now(),
  updated_at timestamp with time zone DEFAULT now(),
  CONSTRAINT sessions_pkey PRIMARY KEY (user_id)
);