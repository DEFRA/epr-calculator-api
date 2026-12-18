BEGIN TRANSACTION;
DROP INDEX [IX_calculator_run_csvfile_metadata_calculator_run_id_filename] ON [calculator_run_csvfile_metadata];

CREATE INDEX [IX_calculator_run_csvfile_metadata_calculator_run_id] ON [calculator_run_csvfile_metadata] ([calculator_run_id]);

DELETE FROM [__EFMigrationsHistory]
WHERE [MigrationId] = N'20261210134732_AddUniqueIndexToCsvFileMetadata';

COMMIT;
GO

