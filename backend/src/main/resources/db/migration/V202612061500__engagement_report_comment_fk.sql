-- Enforce the relationship for new writes before repairing reports left by concurrent removals.
alter table engagement.reports
    add constraint reports_comment_fk foreign key (comment_id)
        references engagement.comments (id) on delete cascade not valid;

delete from engagement.reports r
where not exists (select 1 from engagement.comments c where c.id = r.comment_id);

update engagement.reports r
set resolved_at = greatest(c.removed_at, r.created_at), resolved_by = c.removed_by, resolution = 'REMOVED'
from engagement.comments c
where c.id = r.comment_id and c.removed_at is not null and r.resolved_at is null;

alter table engagement.reports validate constraint reports_comment_fk;

-- Cascading a deletion also needs to find already resolved reports.
create index reports_comment_idx on engagement.reports (comment_id);
