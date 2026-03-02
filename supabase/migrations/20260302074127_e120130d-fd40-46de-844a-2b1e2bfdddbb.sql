
-- Drop old check constraint and add updated one
ALTER TABLE public.packages DROP CONSTRAINT packages_package_type_check;
ALTER TABLE public.packages ADD CONSTRAINT packages_package_type_check CHECK (package_type = ANY (ARRAY['GROUP','INDIVIDUAL','FAMILY','MULTI_COUNTRY']));
