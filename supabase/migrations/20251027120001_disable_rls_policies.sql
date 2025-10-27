-- =====================================================================================
-- Migration: Disable RLS Policies
-- Description: Disables all Row Level Security policies for summaries, generations,
--              and generation_error_logs tables
-- Date: 2025-10-27
-- =====================================================================================

-- =====================================================================================
-- SECTION 1: Disable Policies for Generations Table
-- =====================================================================================

-- Drop all RLS policies for generations table
drop policy if exists "users can select their own generations" on generations;
drop policy if exists "users can insert their own generations" on generations;
drop policy if exists "users can update their own generations" on generations;
drop policy if exists "users can delete their own generations" on generations;

-- =====================================================================================
-- SECTION 2: Disable Policies for Summaries Table
-- =====================================================================================

-- Drop all RLS policies for summaries table
drop policy if exists "users can select their own summaries" on summaries;
drop policy if exists "users can insert their own summaries" on summaries;
drop policy if exists "users can update their own summaries" on summaries;
drop policy if exists "users can delete their own summaries" on summaries;

-- =====================================================================================
-- SECTION 3: Disable Policies for Generation Error Logs Table
-- =====================================================================================

-- Drop all RLS policies for generation_error_logs table
drop policy if exists "users can select their own error logs" on generation_error_logs;
drop policy if exists "users can insert their own error logs" on generation_error_logs;
drop policy if exists "users can update their own error logs" on generation_error_logs;
drop policy if exists "users can delete their own error logs" on generation_error_logs;

-- =====================================================================================
-- END OF MIGRATION
-- =====================================================================================
