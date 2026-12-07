DROP POLICY IF EXISTS "Authenticated read test_instruments" ON public.test_instruments;
CREATE POLICY "Candidates and admins read assigned test instruments"
ON public.test_instruments
FOR SELECT
TO authenticated
USING (
  public.is_any_admin(auth.uid())
  OR EXISTS (
    SELECT 1
    FROM public.activation_codes AS ac
    WHERE lower(ac.candidate_email) = public.my_email()
      AND public.test_instruments.id = ANY(ac.assigned_tests)
  )
);

DROP POLICY IF EXISTS "Authenticated users can manage screening reports" ON public.screening_reports;
DROP POLICY IF EXISTS "Anon admin can manage screening reports" ON public.screening_reports;
CREATE POLICY "Admins manage screening reports"
ON public.screening_reports
FOR ALL
TO authenticated
USING (public.is_any_admin(auth.uid()))
WITH CHECK (public.is_any_admin(auth.uid()));

DROP POLICY IF EXISTS "Public read candidate-photos" ON storage.objects;
CREATE POLICY "Owners and admins list candidate photos"
ON storage.objects
FOR SELECT
TO authenticated
USING (
  bucket_id = 'candidate-photos'
  AND (
    (auth.uid())::text = (storage.foldername(name))[1]
    OR public.is_any_admin(auth.uid())
  )
);