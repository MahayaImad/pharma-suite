"""Choufly : rôle en lecture seule et journal des questions

Choufly traduit une question en français en une requête SQL. La requête ne
doit jamais pouvoir modifier la base : elle tourne dans une transaction en
lecture seule, sous le rôle `choufly_lecture`, qui n'a que le droit de lire.

- rôle `choufly_lecture` (sans connexion) : SELECT sur les tables du schéma
  public, sauf `users` (mots de passe chiffrés de PharmaSuite), `groupware`
  (mots de passe EASYPHARM) et le journal de Choufly lui-même ; l'utilisateur
  de l'API en est membre pour pouvoir faire `SET LOCAL ROLE`. Si l'utilisateur
  qui migre n'a pas le droit de créer un rôle, la migration passe quand même
  et Choufly refuse de répondre tant que le rôle n'existe pas ;
- `choufly_journal` : chaque question (qui, quand, requête SQL, nombre de
  lignes, erreur) et les questions gardées. Jamais les résultats.

Revision ID: 024
Revises: 023
Create Date: 2026-12-10
"""
import sqlalchemy as sa
from alembic import op

revision = "024"
down_revision = "023"
branch_labels = None
depends_on = None

EXCLUES = ("users", "groupware", "choufly_journal")


def upgrade() -> None:
    op.create_table(
        "choufly_journal",
        sa.Column("id", sa.Integer, primary_key=True),
        sa.Column("le", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False),
        sa.Column("par", sa.String(100)),
        sa.Column("question", sa.Text, nullable=False),
        sa.Column("titre", sa.String(200)),
        sa.Column("comprehension", sa.Text),
        sa.Column("sql", sa.Text),
        sa.Column("presentation", sa.JSON),
        sa.Column("nb_lignes", sa.Integer),
        sa.Column("duree_ms", sa.Integer),
        sa.Column("erreur", sa.Text),
        sa.Column("precedente_id", sa.Integer, sa.ForeignKey("choufly_journal.id", ondelete="SET NULL")),
        sa.Column("garde", sa.Boolean, nullable=False, server_default=sa.false()),
    )
    op.create_index("ix_choufly_journal_le", "choufly_journal", ["le"])

    exclues = ", ".join(f"'{t}'" for t in EXCLUES)
    op.get_bind().execute(sa.text(f"""
        DO $choufly$
        DECLARE t record;
        BEGIN
            IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'choufly_lecture') THEN
                CREATE ROLE choufly_lecture NOLOGIN;
            END IF;
            GRANT USAGE ON SCHEMA public TO choufly_lecture;
            FOR t IN SELECT tablename FROM pg_tables
                     WHERE schemaname = 'public' AND tablename NOT IN ({exclues}, 'alembic_version')
            LOOP
                EXECUTE format('GRANT SELECT ON public.%I TO choufly_lecture', t.tablename);
            END LOOP;
            FOR t IN SELECT viewname AS tablename FROM pg_views WHERE schemaname = 'public'
            LOOP
                EXECUTE format('GRANT SELECT ON public.%I TO choufly_lecture', t.tablename);
            END LOOP;
            -- Les tables créées plus tard par le même utilisateur restent lisibles.
            ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO choufly_lecture;
            EXECUTE format('GRANT choufly_lecture TO %I', current_user);
        EXCEPTION WHEN insufficient_privilege THEN
            RAISE NOTICE 'Choufly : droits insuffisants pour créer le rôle choufly_lecture (Choufly restera fermé)';
        END
        $choufly$
    """))


def downgrade() -> None:
    op.get_bind().execute(sa.text("""
        DO $choufly$
        BEGIN
            IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'choufly_lecture') THEN
                ALTER DEFAULT PRIVILEGES IN SCHEMA public REVOKE SELECT ON TABLES FROM choufly_lecture;
                REVOKE ALL ON ALL TABLES IN SCHEMA public FROM choufly_lecture;
                REVOKE USAGE ON SCHEMA public FROM choufly_lecture;
                DROP ROLE choufly_lecture;
            END IF;
        END
        $choufly$
    """))
    op.drop_index("ix_choufly_journal_le", table_name="choufly_journal")
    op.drop_table("choufly_journal")
