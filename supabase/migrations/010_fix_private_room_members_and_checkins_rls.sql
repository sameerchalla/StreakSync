-- ============================================
-- 010: Allow active members (and creators) of private rooms
-- to view room_members and check_ins for that room.
-- Uses SECURITY DEFINER helper functions from 008 to avoid RLS recursion.
-- ============================================

DROP POLICY IF EXISTS "room_members_select_policy" ON public.room_members;

CREATE POLICY "room_members_select_policy" ON public.room_members
  FOR SELECT
  USING (
    auth.uid() = user_id
    OR public.is_room_public(room_id)
    OR public.is_room_creator(auth.uid(), room_id)
    OR public.is_room_member(auth.uid(), room_id)
  );

DROP POLICY IF EXISTS "check_ins_select_policy" ON public.check_ins;

CREATE POLICY "check_ins_select_policy" ON public.check_ins
  FOR SELECT
  USING (
    auth.uid() = user_id
    OR (
      room_id IS NOT NULL
      AND (
        public.is_room_public(room_id)
        OR public.is_room_creator(auth.uid(), room_id)
        OR public.is_room_member(auth.uid(), room_id)
      )
    )
  );
