-- Catalyst Migration 0006: Fees, Announcements & Certificates
-- Implements: fee_structures, fee_allocations, fee_payments,
--              announcements, announcement_reads,
--              certificate_templates, issued_certificates.
-- Enforces: tenant isolation via college_id, student read-only scopes, and verification QR support.

-- 1. FEE STRUCTURES (Master fee plans per class/program)
CREATE TABLE IF NOT EXISTS public.fee_structures (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    academic_year_id UUID NOT NULL REFERENCES public.academic_years(id) ON DELETE RESTRICT,
    program_id UUID NOT NULL REFERENCES public.programs(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g., 'Annual Tuition Fee 2025-26'
    total_amount NUMERIC(10, 2) NOT NULL CHECK (total_amount >= 0),
    due_date DATE NOT NULL,
    breakdown_json JSONB NOT NULL DEFAULT '[]'::jsonb, -- [{ "head": "Tuition", "amount": 45000 }, { "head": "Library", "amount": 5000 }]
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT fee_structures_unique UNIQUE (college_id, academic_year_id, program_id, name)
);

CREATE INDEX IF NOT EXISTS idx_fee_structures_college ON public.fee_structures(college_id, academic_year_id);

-- 2. FEE ALLOCATIONS (Student-specific assigned dues)
CREATE TABLE IF NOT EXISTS public.fee_allocations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    fee_structure_id UUID NOT NULL REFERENCES public.fee_structures(id) ON DELETE CASCADE,
    student_id UUID NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    assigned_amount NUMERIC(10, 2) NOT NULL CHECK (assigned_amount >= 0),
    discount_amount NUMERIC(10, 2) NOT NULL DEFAULT 0.00 CHECK (discount_amount >= 0),
    paid_amount NUMERIC(10, 2) NOT NULL DEFAULT 0.00 CHECK (paid_amount >= 0),
    status TEXT NOT NULL DEFAULT 'unpaid' CHECK (status IN ('unpaid', 'partial', 'paid', 'waived')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT fee_allocations_unique UNIQUE (fee_structure_id, student_id)
);

CREATE INDEX IF NOT EXISTS idx_fee_allocations_student ON public.fee_allocations(student_id, status);
CREATE INDEX IF NOT EXISTS idx_fee_allocations_college ON public.fee_allocations(college_id);

-- 3. FEE PAYMENTS (Ledger of receipts/transactions)
CREATE TABLE IF NOT EXISTS public.fee_payments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    fee_allocation_id UUID NOT NULL REFERENCES public.fee_allocations(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    receipt_number TEXT NOT NULL, -- e.g., 'REC-2026-0001'
    amount_paid NUMERIC(10, 2) NOT NULL CHECK (amount_paid > 0),
    payment_mode TEXT NOT NULL DEFAULT 'cash' CHECK (payment_mode IN ('cash', 'upi', 'bank_transfer', 'cheque', 'online')),
    transaction_ref TEXT,
    payment_date DATE NOT NULL DEFAULT CURRENT_DATE,
    collected_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    remarks TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT fee_payments_unique_receipt UNIQUE (college_id, receipt_number)
);

CREATE INDEX IF NOT EXISTS idx_fee_payments_allocation ON public.fee_payments(fee_allocation_id);
CREATE INDEX IF NOT EXISTS idx_fee_payments_college ON public.fee_payments(college_id, payment_date);

-- 4. ANNOUNCEMENTS & NOTICES
CREATE TABLE IF NOT EXISTS public.announcements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    target_scope TEXT NOT NULL DEFAULT 'all' CHECK (target_scope IN ('all', 'faculty', 'students', 'department', 'section')),
    target_id UUID, -- department_id or section_id when target_scope is specific
    priority TEXT NOT NULL DEFAULT 'normal' CHECK (priority IN ('low', 'normal', 'urgent')),
    attachment_url TEXT,
    published_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    published_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_announcements_college ON public.announcements(college_id, published_at DESC);

-- 5. ANNOUNCEMENT READ RECEIPTS
CREATE TABLE IF NOT EXISTS public.announcement_reads (
    announcement_id UUID NOT NULL REFERENCES public.announcements(id) ON DELETE CASCADE,
    profile_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    read_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (announcement_id, profile_id)
);

-- 6. CERTIFICATE TEMPLATES
CREATE TABLE IF NOT EXISTS public.certificate_templates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    name TEXT NOT NULL, -- e.g., 'Bonafide Certificate', 'Transfer Certificate', 'Course Completion'
    template_type TEXT NOT NULL CHECK (template_type IN ('bonafide', 'transfer', 'completion', 'merit', 'custom')),
    template_html TEXT NOT NULL, -- HTML template with interpolation placeholders {{student_name}}, {{pin}}, etc.
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT certificate_templates_unique UNIQUE (college_id, name)
);

CREATE INDEX IF NOT EXISTS idx_certificate_templates_college ON public.certificate_templates(college_id);

-- 7. ISSUED CERTIFICATES (With tamper-evident verification token)
CREATE TABLE IF NOT EXISTS public.issued_certificates (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    template_id UUID NOT NULL REFERENCES public.certificate_templates(id) ON DELETE RESTRICT,
    student_id UUID NOT NULL REFERENCES public.students(id) ON DELETE CASCADE,
    college_id UUID NOT NULL REFERENCES public.colleges(id) ON DELETE CASCADE,
    certificate_number TEXT NOT NULL, -- e.g., 'CERT-2026-0042'
    verification_token TEXT NOT NULL UNIQUE, -- Random secure token for public QR verification
    issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    rendered_pdf_path TEXT,
    issued_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
    is_revoked BOOLEAN NOT NULL DEFAULT false,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT issued_certificates_unique_num UNIQUE (college_id, certificate_number)
);

CREATE INDEX IF NOT EXISTS idx_issued_certificates_student ON public.issued_certificates(student_id);
CREATE INDEX IF NOT EXISTS idx_issued_certificates_token ON public.issued_certificates(verification_token);
CREATE INDEX IF NOT EXISTS idx_issued_certificates_college ON public.issued_certificates(college_id);

-- -----------------------------------------------------------------------------
-- ROW LEVEL SECURITY (RLS) POLICIES
-- -----------------------------------------------------------------------------

ALTER TABLE public.fee_structures ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.fee_allocations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.fee_payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcements ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.announcement_reads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.certificate_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.issued_certificates ENABLE ROW LEVEL SECURITY;

-- Fee Structures
CREATE POLICY "college_admin_manage_fee_structures" ON public.fee_structures
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_fee_structures" ON public.fee_structures
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- Fee Allocations
CREATE POLICY "college_admin_manage_fee_allocations" ON public.fee_allocations
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "student_select_own_fee_allocations" ON public.fee_allocations
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND student_id = (SELECT private.current_user_student_id())
    );

-- Fee Payments
CREATE POLICY "college_admin_manage_fee_payments" ON public.fee_payments
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "student_select_own_fee_payments" ON public.fee_payments
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND fee_allocation_id IN (
            SELECT id FROM public.fee_allocations
            WHERE student_id = (SELECT private.current_user_student_id())
        )
    );

-- Announcements
CREATE POLICY "staff_manage_announcements" ON public.announcements
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('college_admin', 'faculty')
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
        AND (SELECT role FROM public.profiles WHERE id = auth.uid()) IN ('college_admin', 'faculty')
    );

CREATE POLICY "members_select_announcements" ON public.announcements
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- Announcement Reads
CREATE POLICY "users_manage_own_announcement_reads" ON public.announcement_reads
    FOR ALL TO authenticated
    USING (profile_id = auth.uid())
    WITH CHECK (profile_id = auth.uid());

-- Certificate Templates
CREATE POLICY "college_admin_manage_cert_templates" ON public.certificate_templates
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "members_select_cert_templates" ON public.certificate_templates
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND college_id = (SELECT college_id FROM public.profiles WHERE id = auth.uid())
    );

-- Issued Certificates
CREATE POLICY "college_admin_manage_issued_certificates" ON public.issued_certificates
    FOR ALL TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    )
    WITH CHECK (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND (SELECT private.is_college_admin(college_id))
    );

CREATE POLICY "student_select_own_certificates" ON public.issued_certificates
    FOR SELECT TO authenticated
    USING (
        NOT (SELECT private.is_blocked_by_maintenance(college_id))
        AND student_id = (SELECT private.current_user_student_id())
    );

-- Public Certificate Verification (anon / anyone with the token)
CREATE POLICY "public_verify_certificates" ON public.issued_certificates
    FOR SELECT TO anon
    USING (is_revoked = false);
