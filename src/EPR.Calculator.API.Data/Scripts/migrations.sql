IF OBJECT_ID(N'[__EFMigrationsHistory]') IS NULL
BEGIN
    CREATE TABLE [__EFMigrationsHistory] (
        [MigrationId] nvarchar(150) NOT NULL,
        [ProductVersion] nvarchar(32) NOT NULL,
        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId])
    );
END;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240730085820_AddInitialMigration'
)
BEGIN
    CREATE TABLE [default_parameter_setting_master] (
        [Id] int NOT NULL IDENTITY,
        [parameter_year] nvarchar(250) NOT NULL,
        [effective_from] datetime2 NOT NULL,
        [effective_to] datetime2 NULL,
        [created_by] nvarchar(400) NOT NULL,
        [created_at] datetime2 NOT NULL,
        CONSTRAINT [PK_default_parameter_setting_master] PRIMARY KEY ([Id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240730085820_AddInitialMigration'
)
BEGIN
    CREATE TABLE [default_parameter_template_master] (
        [parameter_unique_ref] nvarchar(450) NOT NULL,
        [parameter_type] nvarchar(250) NOT NULL,
        [parameter_category] nvarchar(250) NOT NULL,
        [valid_Range_from] decimal(18,2) NOT NULL,
        [valid_Range_to] decimal(18,2) NOT NULL,
        CONSTRAINT [PK_default_parameter_template_master] PRIMARY KEY ([parameter_unique_ref])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240730085820_AddInitialMigration'
)
BEGIN
    CREATE TABLE [default_parameter_setting_detail] (
        [Id] int NOT NULL IDENTITY,
        [default_parameter_setting_master_id] int NOT NULL,
        [parameter_unique_ref] nvarchar(450) NOT NULL,
        [parameter_value] decimal(18,2) NOT NULL,
        CONSTRAINT [PK_default_parameter_setting_detail] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_default_parameter_setting_detail_default_parameter_setting_master_default_parameter_setting_master_id] FOREIGN KEY ([default_parameter_setting_master_id]) REFERENCES [default_parameter_setting_master] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_default_parameter_setting_detail_default_parameter_template_master_parameter_unique_ref] FOREIGN KEY ([parameter_unique_ref]) REFERENCES [default_parameter_template_master] ([parameter_unique_ref]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240730085820_AddInitialMigration'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] ON;
    EXEC(N'INSERT INTO [default_parameter_template_master] ([parameter_unique_ref], [parameter_category], [parameter_type], [valid_Range_from], [valid_Range_to])
    VALUES (N''BADEBT-P'', N''Communication costs'', N''Aluminium'', 0.0, 999999999.99),
    (N''COMC-AL'', N''Communication costs'', N''Aluminium'', 0.0, 999999999.99),
    (N''COMC-FC'', N''Communication costs'', N''Fibre composite'', 0.0, 999999999.99),
    (N''COMC-GL'', N''Communication costs'', N''Glass'', 0.0, 999999999.99),
    (N''COMC-OT'', N''Communication costs'', N''Other'', 0.0, 999999999.99),
    (N''COMC-PC'', N''Communication costs'', N''Paper or card'', 0.0, 999999999.99),
    (N''COMC-PL'', N''Communication costs'', N''Plastic'', 0.0, 999999999.99),
    (N''COMC-ST'', N''Communication costs'', N''Steel'', 0.0, 999999999.99),
    (N''COMC-WD'', N''Communication costs'', N''Wood'', 0.0, 999999999.99),
    (N''LAPC-ENG'', N''Local authority data preparation costs'', N''England'', 0.0, 999999999.99),
    (N''LAPC-NIR'', N''Local authority data preparation costs'', N''Northern Ireland'', 0.0, 999999999.99),
    (N''LAPC-SCT'', N''Local authority data preparation costs'', N''Scotland'', 0.0, 999999999.99),
    (N''LAPC-WLS'', N''Local authority data preparation costs'', N''Wales'', 0.0, 999999999.99),
    (N''LEVY-ENG'', N''Levy'', N''England'', 0.0, 999999999.99),
    (N''LEVY-NIR'', N''Levy'', N''Northern Ireland'', 0.0, 999999999.99),
    (N''LEVY-SCT'', N''Levy'', N''Scotland'', 0.0, 999999999.99),
    (N''LEVY-WLS'', N''Levy'', N''Wales'', 0.0, 999999999.99),
    (N''LRET-AL'', N''Late reporting tonnage'', N''Aluminium'', 0.0, 999999999.99),
    (N''LRET-FC'', N''Late reporting tonnage'', N''Aluminium'', 0.0, 999999999.99),
    (N''LRET-GL'', N''Late reporting tonnage'', N''Aluminium'', 0.0, 999999999.99),
    (N''LRET-OT'', N''Late reporting tonnage'', N''Aluminium'', 0.0, 999999999.99),
    (N''LRET-PC'', N''Late reporting tonnage'', N''Aluminium'', 0.0, 999999999.99),
    (N''LRET-PL'', N''Late reporting tonnage'', N''Aluminium'', 0.0, 999999999.99),
    (N''LRET-ST'', N''Late reporting tonnage'', N''Aluminium'', 0.0, 999999999.99),
    (N''LRET-WD'', N''Late reporting tonnage'', N''Aluminium'', 0.0, 999999999.99),
    (N''MATT-AD'', N''Materiality threshold'', N''Amount Decrease'', 0.0, 999999999.99),
    (N''MATT-AI'', N''Materiality threshold'', N''Amount Increase'', 0.0, 999999999.99),
    (N''MATT-PD'', N''Materiality threshold'', N''Percent Decrease'', 0.0, -1000.0),
    (N''MATT-PI'', N''Materiality threshold'', N''Percent Increase'', 0.0, 1000.0),
    (N''SAOC-ENG'', N''Scheme administrator operating costs'', N''England'', 0.0, 999999999.99),
    (N''SAOC-NIR'', N''Scheme administrator operating costs'', N''Northern Ireland'', 0.0, 999999999.99),
    (N''SAOC-SCT'', N''Scheme administrator operating costs'', N''Scotland'', 0.0, 999999999.99),
    (N''SAOC-WLS'', N''Scheme administrator operating costs'', N''Wales'', 0.0, 999999999.99),
    (N''SCSC-ENG'', N''Scheme setup costs'', N''England'', 0.0, 999999999.99),
    (N''SCSC-NIR'', N''Scheme setup costs'', N''Northern Ireland'', 0.0, 999999999.99),
    (N''SCSC-SCT'', N''Scheme setup costs'', N''Scotland'', 0.0, 999999999.99),
    (N''SCSC-WLS'', N''Scheme setup costs'', N''Wales'', 0.0, 999999999.99),
    (N''TONT-AI'', N''Tonnage change threshold'', N''Amount Increase'', 0.0, 999999999.99),
    (N''TONT-DI'', N''Tonnage change threshold'', N''Amount Decrease'', 0.0, 999999999.99),
    (N''TONT-PD'', N''Tonnage change threshold'', N''Percent Decrease'', 0.0, -1000.0),
    (N''TONT-PI'', N''Tonnage change threshold'', N''Percent Increase'', 0.0, 1000.0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240730085820_AddInitialMigration'
)
BEGIN
    CREATE INDEX [IX_default_parameter_setting_detail_default_parameter_setting_master_id] ON [default_parameter_setting_detail] ([default_parameter_setting_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240730085820_AddInitialMigration'
)
BEGIN
    CREATE INDEX [IX_default_parameter_setting_detail_parameter_unique_ref] ON [default_parameter_setting_detail] ([parameter_unique_ref]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240730085820_AddInitialMigration'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240730085820_AddInitialMigration', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731130652_202407311405_UpdateTemplateMaster'
)
BEGIN

                    IF NOT EXISTS (
                        SELECT 1 FROM [default_parameter_template_master]
                        WHERE [parameter_unique_ref] = 'TONT-AD'
                    )
                    BEGIN
                        IF EXISTS (
                            SELECT * FROM [sys].[identity_columns]
                            WHERE [object_id] = OBJECT_ID('default_parameter_template_master')
                        )
                            SET IDENTITY_INSERT [default_parameter_template_master] ON;

                        INSERT INTO [default_parameter_template_master]
                        ([parameter_unique_ref], [parameter_type], [parameter_category], [valid_Range_from], [valid_Range_to])
                        VALUES ('TONT-AD', 'Amount Decrease', 'Tonnage change threshold', 0.00, 999999999.99);

                        IF EXISTS (
                            SELECT * FROM [sys].[identity_columns]
                            WHERE [object_id] = OBJECT_ID('default_parameter_template_master')
                        )
                            SET IDENTITY_INSERT [default_parameter_template_master] OFF;
                    END
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731130652_202407311405_UpdateTemplateMaster'
)
BEGIN

                    UPDATE [default_parameter_setting_detail]
                    SET [parameter_unique_ref] = 'TONT-AD'
                    WHERE [parameter_unique_ref] = 'TONT-DI';
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731130652_202407311405_UpdateTemplateMaster'
)
BEGIN

                    DELETE FROM [default_parameter_template_master]
                    WHERE [parameter_unique_ref] = 'TONT-DI';
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731130652_202407311405_UpdateTemplateMaster'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240731130652_202407311405_UpdateTemplateMaster', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731135218_202407311451_UpdateTemplateMasterValues'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [valid_Range_from] = -1000.0
    WHERE [parameter_unique_ref] = N''MATT-PD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731135218_202407311451_UpdateTemplateMasterValues'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [valid_Range_to] = 0.0
    WHERE [parameter_unique_ref] = N''MATT-PD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731135218_202407311451_UpdateTemplateMasterValues'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [valid_Range_from] = -1000.0
    WHERE [parameter_unique_ref] = N''TONT-PD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731135218_202407311451_UpdateTemplateMasterValues'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [valid_Range_to] = 0.0
    WHERE [parameter_unique_ref] = N''TONT-PD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731135218_202407311451_UpdateTemplateMasterValues'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240731135218_202407311451_UpdateTemplateMasterValues', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731140140_202407311501_UpdateTemplateMasterType'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_type] = N''Fibre Composite''
    WHERE [parameter_unique_ref] = N''LRET-FC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731140140_202407311501_UpdateTemplateMasterType'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_type] = N''Glass''
    WHERE [parameter_unique_ref] = N''LRET-GL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731140140_202407311501_UpdateTemplateMasterType'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_type] = N''Other''
    WHERE [parameter_unique_ref] = N''LRET-OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731140140_202407311501_UpdateTemplateMasterType'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_type] = N''Paper Or Card''
    WHERE [parameter_unique_ref] = N''LRET-PC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731140140_202407311501_UpdateTemplateMasterType'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_type] = N''Plastic''
    WHERE [parameter_unique_ref] = N''LRET-PL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731140140_202407311501_UpdateTemplateMasterType'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_type] = N''Steel''
    WHERE [parameter_unique_ref] = N''LRET-ST'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731140140_202407311501_UpdateTemplateMasterType'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_type] = N''Wood''
    WHERE [parameter_unique_ref] = N''LRET-WD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240731140140_202407311501_UpdateTemplateMasterType'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240731140140_202407311501_UpdateTemplateMasterType', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808120743_UpdateTemplateMaster'
)
BEGIN
    delete dbo.default_parameter_setting_detail where 1=1
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808120743_UpdateTemplateMaster'
)
BEGIN
    delete dbo.default_parameter_setting_master where 1=1
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808120743_UpdateTemplateMaster'
)
BEGIN
    delete dbo.default_parameter_template_master where 1=1
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808120743_UpdateTemplateMaster'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] ON;
    EXEC(N'INSERT INTO [default_parameter_template_master] ([parameter_unique_ref], [parameter_category], [parameter_type], [valid_Range_from], [valid_Range_to])
    VALUES (N''COMC-AL'', N''Aluminium'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-FC'', N''Fibre composite'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-GL'', N''Glass'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-PC'', N''Paper or card'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-PL'', N''Plastic'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-ST'', N''Steel'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-WD'', N''Wood'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-OT'', N''Other'', N''Communication costs'', 0.0, 999999999.99),
    (N''SAOC-ENG'', N''England'', N''Scheme administrator operating costs'', 0.0, 999999999.99),
    (N''SAOC-WLS'', N''Wales'', N''Scheme administrator operating costs'', 0.0, 999999999.99),
    (N''SAOC-SCT'', N''Scotland'', N''Scheme administrator operating costs'', 0.0, 999999999.99),
    (N''SAOC-NIR'', N''Northern Ireland'', N''Scheme administrator operating costs'', 0.0, 999999999.99),
    (N''LAPC-ENG'', N''England'', N''Local authority data preparation costs'', 0.0, 999999999.99),
    (N''LAPC-WLS'', N''Wales'', N''Local authority data preparation costs'', 0.0, 999999999.99),
    (N''LAPC-SCT'', N''Scotland'', N''Local authority data preparation costs'', 0.0, 999999999.99),
    (N''LAPC-NIR'', N''Northern Ireland'', N''Local authority data preparation costs'', 0.0, 999999999.99),
    (N''SCSC-ENG'', N''England'', N''Scheme setup costs'', 0.0, 999999999.99),
    (N''SCSC-WLS'', N''Wales'', N''Scheme setup costs'', 0.0, 999999999.99),
    (N''SCSC-SCT'', N''Scotland'', N''Scheme setup costs'', 0.0, 999999999.99),
    (N''SCSC-NIR'', N''Northern Ireland'', N''Scheme setup costs'', 0.0, 999999999.99),
    (N''LRET-AL'', N''Aluminium'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-FC'', N''Fibre composite'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-GL'', N''Glass'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-PC'', N''Paper or card'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-PL'', N''Plastic'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-ST'', N''Steel'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-WD'', N''Wood'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-OT'', N''Other'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''BADEBT-P'', N''BadDebt'', N''Bad debt provision percentage'', 0.0, 999.99),
    (N''MATT-AI'', N''Amount Increase'', N''Materiality threshold'', 0.0, 999999999.99),
    (N''MATT-AD'', N''Amount Decrease'', N''Materiality threshold'', -999999999.99, 0.0),
    (N''MATT-PI'', N''Percent Increase'', N''Materiality threshold'', 0.0, 999.99),
    (N''MATT-PD'', N''Percent Decrease'', N''Materiality threshold'', -999.99, 0.0),
    (N''TONT-AI'', N''Amount Increase'', N''Tonnage change threshold'', 0.0, 999999999.99),
    (N''TONT-AD'', N''Amount Decrease'', N''Tonnage change threshold'', -999999999.99, 0.0),
    (N''TONT-PI'', N''Percent Increase'', N''Tonnage change threshold'', 0.0, 999.99),
    (N''TONT-PD'', N''Percent Decrease'', N''Tonnage change threshold'', -999.99, 0.0),
    (N''LEVY-ENG'', N''England'', N''Levy'', 0.0, 999999999.99),
    (N''LEVY-WLS'', N''Wales'', N''Levy'', 0.0, 999999999.99),
    (N''LEVY-SCT'', N''Scotland'', N''Levy'', 0.0, 999999999.99),
    (N''LEVY-NIR'', N''Northern Ireland'', N''Levy'', 0.0, 999999999.99)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240808120743_UpdateTemplateMaster'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240808120743_UpdateTemplateMaster', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240809123714_decimalPrecision'
)
BEGIN
    DECLARE @var nvarchar(max);
    SELECT @var = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[default_parameter_template_master]') AND [c].[name] = N'valid_Range_to');
    IF @var IS NOT NULL EXEC(N'ALTER TABLE [default_parameter_template_master] DROP CONSTRAINT ' + @var + ';');
    ALTER TABLE [default_parameter_template_master] ALTER COLUMN [valid_Range_to] decimal(18,3) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240809123714_decimalPrecision'
)
BEGIN
    DECLARE @var1 nvarchar(max);
    SELECT @var1 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[default_parameter_template_master]') AND [c].[name] = N'valid_Range_from');
    IF @var1 IS NOT NULL EXEC(N'ALTER TABLE [default_parameter_template_master] DROP CONSTRAINT ' + @var1 + ';');
    ALTER TABLE [default_parameter_template_master] ALTER COLUMN [valid_Range_from] decimal(18,3) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240809123714_decimalPrecision'
)
BEGIN
    DECLARE @var2 nvarchar(max);
    SELECT @var2 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[default_parameter_setting_detail]') AND [c].[name] = N'parameter_value');
    IF @var2 IS NOT NULL EXEC(N'ALTER TABLE [default_parameter_setting_detail] DROP CONSTRAINT ' + @var2 + ';');
    ALTER TABLE [default_parameter_setting_detail] ALTER COLUMN [parameter_value] decimal(18,3) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240809123714_decimalPrecision'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240809123714_decimalPrecision', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240809131657_UpdateTemplateMasterData'
)
BEGIN
    delete dbo.default_parameter_setting_detail where 1=1
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240809131657_UpdateTemplateMasterData'
)
BEGIN
    delete dbo.default_parameter_setting_master where 1=1
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240809131657_UpdateTemplateMasterData'
)
BEGIN
    delete dbo.default_parameter_template_master where 1=1
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240809131657_UpdateTemplateMasterData'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] ON;
    EXEC(N'INSERT INTO [default_parameter_template_master] ([parameter_unique_ref], [parameter_category], [parameter_type], [valid_Range_from], [valid_Range_to])
    VALUES (N''COMC-AL'', N''Aluminium'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-FC'', N''Fibre composite'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-GL'', N''Glass'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-PC'', N''Paper or card'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-PL'', N''Plastic'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-ST'', N''Steel'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-WD'', N''Wood'', N''Communication costs'', 0.0, 999999999.99),
    (N''COMC-OT'', N''Other'', N''Communication costs'', 0.0, 999999999.99),
    (N''SAOC-ENG'', N''England'', N''Scheme administrator operating costs'', 0.0, 999999999.99),
    (N''SAOC-WLS'', N''Wales'', N''Scheme administrator operating costs'', 0.0, 999999999.99),
    (N''SAOC-SCT'', N''Scotland'', N''Scheme administrator operating costs'', 0.0, 999999999.99),
    (N''SAOC-NIR'', N''Northern Ireland'', N''Scheme administrator operating costs'', 0.0, 999999999.99),
    (N''LAPC-ENG'', N''England'', N''Local authority data preparation costs'', 0.0, 999999999.99),
    (N''LAPC-WLS'', N''Wales'', N''Local authority data preparation costs'', 0.0, 999999999.99),
    (N''LAPC-SCT'', N''Scotland'', N''Local authority data preparation costs'', 0.0, 999999999.99),
    (N''LAPC-NIR'', N''Northern Ireland'', N''Local authority data preparation costs'', 0.0, 999999999.99),
    (N''SCSC-ENG'', N''England'', N''Scheme setup costs'', 0.0, 999999999.99),
    (N''SCSC-WLS'', N''Wales'', N''Scheme setup costs'', 0.0, 999999999.99),
    (N''SCSC-SCT'', N''Scotland'', N''Scheme setup costs'', 0.0, 999999999.99),
    (N''SCSC-NIR'', N''Northern Ireland'', N''Scheme setup costs'', 0.0, 999999999.99),
    (N''LRET-AL'', N''Aluminium'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-FC'', N''Fibre composite'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-GL'', N''Glass'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-PC'', N''Paper or card'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-PL'', N''Plastic'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-ST'', N''Steel'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-WD'', N''Wood'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-OT'', N''Other'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''BADEBT-P'', N''BadDebt'', N''Bad debt provision percentage'', 0.0, 999.99),
    (N''MATT-AI'', N''Amount Increase'', N''Materiality threshold'', 0.0, 999999999.99),
    (N''MATT-AD'', N''Amount Decrease'', N''Materiality threshold'', -999999999.99, 0.0),
    (N''MATT-PI'', N''Percent Increase'', N''Materiality threshold'', 0.0, 999.99),
    (N''MATT-PD'', N''Percent Decrease'', N''Materiality threshold'', -999.99, 0.0),
    (N''TONT-AI'', N''Amount Increase'', N''Tonnage change threshold'', 0.0, 999999999.99),
    (N''TONT-AD'', N''Amount Decrease'', N''Tonnage change threshold'', -999999999.99, 0.0),
    (N''TONT-PI'', N''Percent Increase'', N''Tonnage change threshold'', 0.0, 999.99),
    (N''TONT-PD'', N''Percent Decrease'', N''Tonnage change threshold'', -999.99, 0.0),
    (N''LEVY-ENG'', N''England'', N''Levy'', 0.0, 999999999.99),
    (N''LEVY-WLS'', N''Wales'', N''Levy'', 0.0, 999999999.99),
    (N''LEVY-SCT'', N''Scotland'', N''Levy'', 0.0, 999999999.99),
    (N''LEVY-NIR'', N''Northern Ireland'', N''Levy'', 0.0, 999999999.99)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240809131657_UpdateTemplateMasterData'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240809131657_UpdateTemplateMasterData', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240814103125_UpdateBadDebtInTemplateMaster'
)
BEGIN
    update dbo.default_parameter_template_master
    set parameter_type = 'Bad debt provision',
    parameter_category = 'Percentage'
    where parameter_type like '%Bad debt provision percentage%'

END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240814103125_UpdateBadDebtInTemplateMaster'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240814103125_UpdateBadDebtInTemplateMaster', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240902153316_AddCalcRunTables'
)
BEGIN
    CREATE TABLE [calculator_run_classification] (
        [id] int NOT NULL IDENTITY,
        [status] nvarchar(250) NOT NULL,
        [created_by] nvarchar(400) NOT NULL,
        [created_at] datetime2 NOT NULL,
        CONSTRAINT [PK_calculator_run_classification] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240902153316_AddCalcRunTables'
)
BEGIN
    CREATE TABLE [calculator_run] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_classification_id] int NOT NULL,
        [name] nvarchar(250) NOT NULL,
        [financial_year] nvarchar(250) NOT NULL,
        [created_by] nvarchar(400) NOT NULL,
        [created_at] datetime2 NOT NULL,
        [updated_by] nvarchar(400) NULL,
        [updated_at] datetime2 NULL,
        CONSTRAINT [PK_calculator_run] PRIMARY KEY ([id]),
        CONSTRAINT [FK_calculator_run_calculator_run_classification_calculator_run_classification_id] FOREIGN KEY ([calculator_run_classification_id]) REFERENCES [calculator_run_classification] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240902153316_AddCalcRunTables'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'created_at', N'created_by', N'status') AND [object_id] = OBJECT_ID(N'[calculator_run_classification]'))
        SET IDENTITY_INSERT [calculator_run_classification] ON;
    EXEC(N'INSERT INTO [calculator_run_classification] ([id], [created_at], [created_by], [status])
    VALUES (1, ''2024-09-02T16:33:15.3358091+01:00'', N''Test User'', N''IN THE QUEUE''),
    (2, ''2024-09-02T16:33:15.3358097+01:00'', N''Test User'', N''RUNNING''),
    (3, ''2024-09-02T16:33:15.3358102+01:00'', N''Test User'', N''UNCLASSIFIED''),
    (4, ''2024-09-02T16:33:15.3358106+01:00'', N''Test User'', N''PLAY''),
    (5, ''2024-09-02T16:33:15.3358110+01:00'', N''Test User'', N''ERROR'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'created_at', N'created_by', N'status') AND [object_id] = OBJECT_ID(N'[calculator_run_classification]'))
        SET IDENTITY_INSERT [calculator_run_classification] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240902153316_AddCalcRunTables'
)
BEGIN
    CREATE INDEX [IX_calculator_run_calculator_run_classification_id] ON [calculator_run] ([calculator_run_classification_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240902153316_AddCalcRunTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240902153316_AddCalcRunTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    CREATE TABLE [lapcap_data_master] (
        [id] int NOT NULL IDENTITY,
        [year] nvarchar(50) NOT NULL,
        [effective_from] datetime2 NOT NULL,
        [effective_to] datetime2 NULL,
        [created_by] nvarchar(400) NOT NULL,
        [created_at] datetime2 NOT NULL,
        CONSTRAINT [PK_lapcap_data_master] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    CREATE TABLE [lapcap_data_template_master] (
        [unique_ref] nvarchar(400) NOT NULL,
        [country] nvarchar(400) NOT NULL,
        [material] nvarchar(400) NOT NULL,
        [total_cost_from] decimal(18,2) NOT NULL,
        [total_cost_to] decimal(18,2) NOT NULL,
        CONSTRAINT [PK_lapcap_data_template_master] PRIMARY KEY ([unique_ref])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    CREATE TABLE [lapcap_data_detail] (
        [id] int NOT NULL IDENTITY,
        [lapcap_data_master_id] int NOT NULL,
        [lapcap_data_template_master_unique_ref] nvarchar(400) NOT NULL,
        [total_cost] decimal(18,2) NOT NULL,
        CONSTRAINT [PK_lapcap_data_detail] PRIMARY KEY ([id]),
        CONSTRAINT [FK_lapcap_data_detail_lapcap_data_master_lapcap_data_master_id] FOREIGN KEY ([lapcap_data_master_id]) REFERENCES [lapcap_data_master] ([id]) ON DELETE CASCADE,
        CONSTRAINT [FK_lapcap_data_detail_lapcap_data_template_master_lapcap_data_template_master_unique_ref] FOREIGN KEY ([lapcap_data_template_master_unique_ref]) REFERENCES [lapcap_data_template_master] ([unique_ref]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-05T12:05:03.7732558+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-05T12:05:03.7732561+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-05T12:05:03.7732563+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-05T12:05:03.7732565+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-05T12:05:03.7732567+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    CREATE INDEX [IX_lapcap_data_detail_lapcap_data_master_id] ON [lapcap_data_detail] ([lapcap_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    CREATE UNIQUE INDEX [IX_lapcap_data_detail_lapcap_data_template_master_unique_ref] ON [lapcap_data_detail] ([lapcap_data_template_master_unique_ref]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905110503_LapcapData'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240905110503_LapcapData', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905121521_LapcapDataSeed'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-05T13:15:21.5953009+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905121521_LapcapDataSeed'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-05T13:15:21.5953012+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905121521_LapcapDataSeed'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-05T13:15:21.5953014+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905121521_LapcapDataSeed'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-05T13:15:21.5953017+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905121521_LapcapDataSeed'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-05T13:15:21.5953019+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905121521_LapcapDataSeed'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'unique_ref', N'country', N'material', N'total_cost_from', N'total_cost_to') AND [object_id] = OBJECT_ID(N'[lapcap_data_template_master]'))
        SET IDENTITY_INSERT [lapcap_data_template_master] ON;
    EXEC(N'INSERT INTO [lapcap_data_template_master] ([unique_ref], [country], [material], [total_cost_from], [total_cost_to])
    VALUES (N''ENG-AL'', N''England'', N''Aluminium'', 0.0, 999999999.99),
    (N''ENG-FC'', N''England'', N''Fibre composite'', 0.0, 999999999.99),
    (N''ENG-GL'', N''England'', N''Glass'', 0.0, 999999999.99),
    (N''ENG-OT'', N''England'', N''Other'', 0.0, 999999999.99),
    (N''ENG-PC'', N''England'', N''Paper or card'', 0.0, 999999999.99),
    (N''ENG-PL'', N''England'', N''Plastic'', 0.0, 999999999.99),
    (N''ENG-ST'', N''England'', N''Steel'', 0.0, 999999999.99),
    (N''ENG-WD'', N''England'', N''Wood'', 0.0, 999999999.99),
    (N''NI-AL'', N''NI'', N''Aluminium'', 0.0, 999999999.99),
    (N''NI-FC'', N''NI'', N''Fibre composite'', 0.0, 999999999.99),
    (N''NI-GL'', N''NI'', N''Glass'', 0.0, 999999999.99),
    (N''NI-OT'', N''NI'', N''Other'', 0.0, 999999999.99),
    (N''NI-PC'', N''NI'', N''Paper or card'', 0.0, 999999999.99),
    (N''NI-PL'', N''NI'', N''Plastic'', 0.0, 999999999.99),
    (N''NI-ST'', N''NI'', N''Steel'', 0.0, 999999999.99),
    (N''NI-WD'', N''NI'', N''Wood'', 0.0, 999999999.99),
    (N''SCT-AL'', N''Scotland'', N''Aluminium'', 0.0, 999999999.99),
    (N''SCT-FC'', N''Scotland'', N''Fibre composite'', 0.0, 999999999.99),
    (N''SCT-GL'', N''Scotland'', N''Glass'', 0.0, 999999999.99),
    (N''SCT-OT'', N''Scotland'', N''Other'', 0.0, 999999999.99),
    (N''SCT-PC'', N''Scotland'', N''Paper or card'', 0.0, 999999999.99),
    (N''SCT-PL'', N''Scotland'', N''Plastic'', 0.0, 999999999.99),
    (N''SCT-ST'', N''Scotland'', N''Steel'', 0.0, 999999999.99),
    (N''SCT-WD'', N''Scotland'', N''Wood'', 0.0, 999999999.99),
    (N''WLS-AL'', N''Wales'', N''Aluminium'', 0.0, 999999999.99),
    (N''WLS-FC'', N''Wales'', N''Fibre composite'', 0.0, 999999999.99),
    (N''WLS-GL'', N''Wales'', N''Glass'', 0.0, 999999999.99),
    (N''WLS-OT'', N''Wales'', N''Other'', 0.0, 999999999.99),
    (N''WLS-PC'', N''Wales'', N''Paper or card'', 0.0, 999999999.99),
    (N''WLS-PL'', N''Wales'', N''Plastic'', 0.0, 999999999.99),
    (N''WLS-ST'', N''Wales'', N''Steel'', 0.0, 999999999.99),
    (N''WLS-WD'', N''Wales'', N''Wood'', 0.0, 999999999.99)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'unique_ref', N'country', N'material', N'total_cost_from', N'total_cost_to') AND [object_id] = OBJECT_ID(N'[lapcap_data_template_master]'))
        SET IDENTITY_INSERT [lapcap_data_template_master] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240905121521_LapcapDataSeed'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240905121521_LapcapDataSeed', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240909095829_LapcapRelationship'
)
BEGIN
    DROP INDEX [IX_lapcap_data_detail_lapcap_data_template_master_unique_ref] ON [lapcap_data_detail];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240909095829_LapcapRelationship'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-09T10:58:28.7309507+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240909095829_LapcapRelationship'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-09T10:58:28.7309513+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240909095829_LapcapRelationship'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-09T10:58:28.7309519+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240909095829_LapcapRelationship'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-09T10:58:28.7309523+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240909095829_LapcapRelationship'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-09-09T10:58:28.7309528+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240909095829_LapcapRelationship'
)
BEGIN
    CREATE INDEX [IX_lapcap_data_detail_lapcap_data_template_master_unique_ref] ON [lapcap_data_detail] ([lapcap_data_template_master_unique_ref]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240909095829_LapcapRelationship'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240909095829_LapcapRelationship', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240924094510_DeleteLevyFromDefaultParamaterMaster'
)
BEGIN
    delete d from dbo.default_parameter_setting_detail d
    inner join dbo.default_parameter_template_master m
    on d.parameter_unique_ref = m.parameter_unique_ref
    where m.parameter_type = 'Levy'

END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240924094510_DeleteLevyFromDefaultParamaterMaster'
)
BEGIN
    delete from dbo.default_parameter_template_master where parameter_type = 'Levy'
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240924094510_DeleteLevyFromDefaultParamaterMaster'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240924094510_DeleteLevyFromDefaultParamaterMaster', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240924110427_AddCommunicationCostsDefaultParamaterMaster'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] ON;
    EXEC(N'INSERT INTO [default_parameter_template_master] ([parameter_unique_ref], [parameter_category], [parameter_type], [valid_Range_from], [valid_Range_to])
    VALUES (N''COMC-UK'', N''United Kingdom'', N''Communication costs by country'', 0.0, 999999999.99),
    (N''COMC-ENG'', N''England'', N''Communication costs by country'', 0.0, 999999999.99),
    (N''COMC-WLS'', N''Wales'', N''Communication costs by country'', 0.0, 999999999.99),
    (N''COMC-SCT'', N''Scotland'', N''Communication costs by country'', 0.0, 999999999.99),
    (N''COMC-NIR'', N''Northern Ireland'', N''Communication costs by country'', 0.0, 999999999.99)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240924110427_AddCommunicationCostsDefaultParamaterMaster'
)
BEGIN
    update dbo.default_parameter_template_master
    set parameter_type = 'Communication costs by material'
    where parameter_type = 'Communication costs'

END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240924110427_AddCommunicationCostsDefaultParamaterMaster'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240924110427_AddCommunicationCostsDefaultParamaterMaster', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240924194409_UpdateLapcapDataMasterYearColumnName'
)
BEGIN
    EXEC sp_rename N'[dbo].[lapcap_data_master].[year]', N'projection_year', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20240924194409_UpdateLapcapDataMasterYearColumnName'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20240924194409_UpdateLapcapDataMasterYearColumnName', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [calculator_run_organization_data_master_id] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [calculator_run_pom_data_master_id] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [default_parameter_setting_master_id] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [lapcap_data_master_id] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE TABLE [calculator_run_organization_data_master] (
        [id] int NOT NULL IDENTITY,
        [calendar_year] nvarchar(max) NOT NULL,
        [effective_from] datetime2 NOT NULL,
        [effective_to] datetime2 NULL,
        [created_by] nvarchar(max) NOT NULL,
        [created_at] datetime2 NOT NULL,
        CONSTRAINT [PK_calculator_run_organization_data_master] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE TABLE [calculator_run_pom_data_master] (
        [id] int NOT NULL IDENTITY,
        [calendar_year] nvarchar(max) NOT NULL,
        [effective_from] datetime2 NOT NULL,
        [effective_to] datetime2 NULL,
        [created_by] nvarchar(max) NOT NULL,
        [created_at] datetime2 NOT NULL,
        CONSTRAINT [PK_calculator_run_pom_data_master] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE TABLE [organization_data] (
        [organisation_id] nvarchar(400) NOT NULL,
        [subsidiary_id] nvarchar(400) NOT NULL,
        [organisation_name] nvarchar(400) NOT NULL,
        [load_ts] datetime2 NOT NULL,
        CONSTRAINT [PK_organization_data] PRIMARY KEY ([organisation_id], [subsidiary_id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE TABLE [pom_data] (
        [organisation_id] nvarchar(400) NOT NULL,
        [subsidiary_id] nvarchar(400) NOT NULL,
        [submission_period] nvarchar(400) NOT NULL,
        [packaging_activity] nvarchar(400) NULL,
        [packaging_type] nvarchar(400) NULL,
        [packaging_class] nvarchar(400) NULL,
        [packaging_material] nvarchar(400) NULL,
        [packaging_material_weight] nvarchar(400) NULL,
        [load_ts] datetime2 NOT NULL,
        CONSTRAINT [PK_pom_data] PRIMARY KEY ([organisation_id], [subsidiary_id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE TABLE [calculator_run_organization_data_detail] (
        [organisation_id] nvarchar(400) NOT NULL,
        [subsidiary_id] nvarchar(400) NOT NULL,
        [organisation_name] nvarchar(400) NOT NULL,
        [load_ts] datetime2 NOT NULL,
        [calculator_run_organization_data_master_id] int NOT NULL,
        CONSTRAINT [PK_calculator_run_organization_data_detail] PRIMARY KEY ([organisation_id], [subsidiary_id]),
        CONSTRAINT [FK_calculator_run_organization_data_detail_calculator_run_organization_data_master_calculator_run_organization_data_master_id] FOREIGN KEY ([calculator_run_organization_data_master_id]) REFERENCES [calculator_run_organization_data_master] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE TABLE [calculator_run_pom_data_detail] (
        [organisation_id] nvarchar(400) NOT NULL,
        [subsidiary_id] nvarchar(400) NOT NULL,
        [submission_period] nvarchar(400) NOT NULL,
        [packaging_activity] nvarchar(400) NULL,
        [packaging_type] nvarchar(400) NULL,
        [packaging_class] nvarchar(400) NULL,
        [packaging_material] nvarchar(400) NULL,
        [packaging_material_weight] nvarchar(400) NULL,
        [load_ts] datetime2 NOT NULL,
        [calculator_run_pom_data_master_id] int NOT NULL,
        CONSTRAINT [PK_calculator_run_pom_data_detail] PRIMARY KEY ([organisation_id], [subsidiary_id]),
        CONSTRAINT [FK_calculator_run_pom_data_detail_calculator_run_pom_data_master_calculator_run_pom_data_master_id] FOREIGN KEY ([calculator_run_pom_data_master_id]) REFERENCES [calculator_run_pom_data_master] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-04T14:46:49.1790461+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-04T14:46:49.1790464+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-04T14:46:49.1790466+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-04T14:46:49.1790469+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-04T14:46:49.1790471+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE INDEX [IX_calculator_run_calculator_run_organization_data_master_id] ON [calculator_run] ([calculator_run_organization_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE INDEX [IX_calculator_run_calculator_run_pom_data_master_id] ON [calculator_run] ([calculator_run_pom_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE INDEX [IX_calculator_run_default_parameter_setting_master_id] ON [calculator_run] ([default_parameter_setting_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE INDEX [IX_calculator_run_lapcap_data_master_id] ON [calculator_run] ([lapcap_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE INDEX [IX_calculator_run_organization_data_detail_calculator_run_organization_data_master_id] ON [calculator_run_organization_data_detail] ([calculator_run_organization_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    CREATE INDEX [IX_calculator_run_pom_data_detail_calculator_run_pom_data_master_id] ON [calculator_run_pom_data_detail] ([calculator_run_pom_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    ALTER TABLE [calculator_run] ADD CONSTRAINT [FK_calculator_run_calculator_run_organization_data_master_calculator_run_organization_data_master_id] FOREIGN KEY ([calculator_run_organization_data_master_id]) REFERENCES [calculator_run_organization_data_master] ([id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    ALTER TABLE [calculator_run] ADD CONSTRAINT [FK_calculator_run_calculator_run_pom_data_master_calculator_run_pom_data_master_id] FOREIGN KEY ([calculator_run_pom_data_master_id]) REFERENCES [calculator_run_pom_data_master] ([id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    ALTER TABLE [calculator_run] ADD CONSTRAINT [FK_calculator_run_default_parameter_setting_master_default_parameter_setting_master_id] FOREIGN KEY ([default_parameter_setting_master_id]) REFERENCES [default_parameter_setting_master] ([Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    ALTER TABLE [calculator_run] ADD CONSTRAINT [FK_calculator_run_lapcap_data_master_lapcap_data_master_id] FOREIGN KEY ([lapcap_data_master_id]) REFERENCES [lapcap_data_master] ([id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241004134649_CalcRunTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241004134649_CalcRunTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241007082551_CalcRunMinorChanges'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-07T09:25:51.2638112+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241007082551_CalcRunMinorChanges'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-07T09:25:51.2638115+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241007082551_CalcRunMinorChanges'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-07T09:25:51.2638118+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241007082551_CalcRunMinorChanges'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-07T09:25:51.2638120+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241007082551_CalcRunMinorChanges'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-07T09:25:51.2638127+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241007082551_CalcRunMinorChanges'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241007082551_CalcRunMinorChanges', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    ALTER TABLE [pom_data] DROP CONSTRAINT [PK_pom_data];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    ALTER TABLE [organization_data] DROP CONSTRAINT [PK_organization_data];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    EXEC sp_rename N'[organization_data]', N'organisation_data', 'OBJECT';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    DECLARE @var3 nvarchar(max);
    SELECT @var3 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[pom_data]') AND [c].[name] = N'subsidiary_id');
    IF @var3 IS NOT NULL EXEC(N'ALTER TABLE [pom_data] DROP CONSTRAINT ' + @var3 + ';');
    ALTER TABLE [pom_data] ALTER COLUMN [subsidiary_id] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    DECLARE @var4 nvarchar(max);
    SELECT @var4 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[pom_data]') AND [c].[name] = N'organisation_id');
    IF @var4 IS NOT NULL EXEC(N'ALTER TABLE [pom_data] DROP CONSTRAINT ' + @var4 + ';');
    ALTER TABLE [pom_data] ALTER COLUMN [organisation_id] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    DECLARE @var5 nvarchar(max);
    SELECT @var5 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[organisation_data]') AND [c].[name] = N'subsidiary_id');
    IF @var5 IS NOT NULL EXEC(N'ALTER TABLE [organisation_data] DROP CONSTRAINT ' + @var5 + ';');
    ALTER TABLE [organisation_data] ALTER COLUMN [subsidiary_id] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    DECLARE @var6 nvarchar(max);
    SELECT @var6 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[organisation_data]') AND [c].[name] = N'organisation_id');
    IF @var6 IS NOT NULL EXEC(N'ALTER TABLE [organisation_data] DROP CONSTRAINT ' + @var6 + ';');
    ALTER TABLE [organisation_data] ALTER COLUMN [organisation_id] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-18T12:04:37.8212280+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-18T12:04:37.8212289+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-18T12:04:37.8212296+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-18T12:04:37.8212302+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-18T12:04:37.8212308+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018110438_OrganisationAndPomChanges'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241018110438_OrganisationAndPomChanges', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018130224_UpdateOtherMaterialsDefaultParameterMaster'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_category] = N''Other materials''
    WHERE [parameter_unique_ref] = N''COMC-OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241018130224_UpdateOtherMaterialsDefaultParameterMaster'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241018130224_UpdateOtherMaterialsDefaultParameterMaster', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021102314_UpdateOtherMaterialsLateReportingTonnage'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_category] = N''Other materials''
    WHERE [parameter_unique_ref] = N''LRET-OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021102314_UpdateOtherMaterialsLateReportingTonnage'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241021102314_UpdateOtherMaterialsLateReportingTonnage', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    ALTER TABLE [calculator_run_pom_data_detail] DROP CONSTRAINT [PK_calculator_run_pom_data_detail];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] DROP CONSTRAINT [PK_calculator_run_organization_data_detail];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    ALTER TABLE [calculator_run_pom_data_detail] ADD [Id] int NOT NULL IDENTITY;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [Id] int NOT NULL IDENTITY;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    ALTER TABLE [calculator_run_pom_data_detail] ADD CONSTRAINT [PK_calculator_run_pom_data_detail] PRIMARY KEY ([Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD CONSTRAINT [PK_calculator_run_organization_data_detail] PRIMARY KEY ([Id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-21T12:07:01.5507348+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-21T12:07:01.5507355+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-21T12:07:01.5507360+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-21T12:07:01.5507365+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-21T12:07:01.5507370+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021110702_CalcRunPomAndOrganisationRemoveKeys'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241021110702_CalcRunPomAndOrganisationRemoveKeys', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021130056_OrganisationIdAndSubsidaryIdNullable'
)
BEGIN
    DECLARE @var7 nvarchar(max);
    SELECT @var7 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_pom_data_detail]') AND [c].[name] = N'subsidiary_id');
    IF @var7 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_pom_data_detail] DROP CONSTRAINT ' + @var7 + ';');
    ALTER TABLE [calculator_run_pom_data_detail] ALTER COLUMN [subsidiary_id] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021130056_OrganisationIdAndSubsidaryIdNullable'
)
BEGIN
    DECLARE @var8 nvarchar(max);
    SELECT @var8 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_pom_data_detail]') AND [c].[name] = N'organisation_id');
    IF @var8 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_pom_data_detail] DROP CONSTRAINT ' + @var8 + ';');
    ALTER TABLE [calculator_run_pom_data_detail] ALTER COLUMN [organisation_id] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021130056_OrganisationIdAndSubsidaryIdNullable'
)
BEGIN
    DECLARE @var9 nvarchar(max);
    SELECT @var9 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_organization_data_detail]') AND [c].[name] = N'subsidiary_id');
    IF @var9 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_organization_data_detail] DROP CONSTRAINT ' + @var9 + ';');
    ALTER TABLE [calculator_run_organization_data_detail] ALTER COLUMN [subsidiary_id] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021130056_OrganisationIdAndSubsidaryIdNullable'
)
BEGIN
    DECLARE @var10 nvarchar(max);
    SELECT @var10 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_organization_data_detail]') AND [c].[name] = N'organisation_id');
    IF @var10 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_organization_data_detail] DROP CONSTRAINT ' + @var10 + ';');
    ALTER TABLE [calculator_run_organization_data_detail] ALTER COLUMN [organisation_id] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021130056_OrganisationIdAndSubsidaryIdNullable'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-21T14:00:55.5936723+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021130056_OrganisationIdAndSubsidaryIdNullable'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-21T14:00:55.5936733+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021130056_OrganisationIdAndSubsidaryIdNullable'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-21T14:00:55.5936740+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021130056_OrganisationIdAndSubsidaryIdNullable'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-21T14:00:55.5936746+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021130056_OrganisationIdAndSubsidaryIdNullable'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-21T14:00:55.5936754+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241021130056_OrganisationIdAndSubsidaryIdNullable'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241021130056_OrganisationIdAndSubsidaryIdNullable', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024125526_OrganisationIDToInt'
)
BEGIN
    DECLARE @var11 nvarchar(max);
    SELECT @var11 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[pom_data]') AND [c].[name] = N'organisation_id');
    IF @var11 IS NOT NULL EXEC(N'ALTER TABLE [pom_data] DROP CONSTRAINT ' + @var11 + ';');
    ALTER TABLE [pom_data] ALTER COLUMN [organisation_id] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024125526_OrganisationIDToInt'
)
BEGIN
    DECLARE @var12 nvarchar(max);
    SELECT @var12 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[organisation_data]') AND [c].[name] = N'organisation_id');
    IF @var12 IS NOT NULL EXEC(N'ALTER TABLE [organisation_data] DROP CONSTRAINT ' + @var12 + ';');
    ALTER TABLE [organisation_data] ALTER COLUMN [organisation_id] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024125526_OrganisationIDToInt'
)
BEGIN
    DECLARE @var13 nvarchar(max);
    SELECT @var13 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_pom_data_detail]') AND [c].[name] = N'organisation_id');
    IF @var13 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_pom_data_detail] DROP CONSTRAINT ' + @var13 + ';');
    ALTER TABLE [calculator_run_pom_data_detail] ALTER COLUMN [organisation_id] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024125526_OrganisationIDToInt'
)
BEGIN
    DECLARE @var14 nvarchar(max);
    SELECT @var14 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_organization_data_detail]') AND [c].[name] = N'organisation_id');
    IF @var14 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_organization_data_detail] DROP CONSTRAINT ' + @var14 + ';');
    ALTER TABLE [calculator_run_organization_data_detail] ALTER COLUMN [organisation_id] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024125526_OrganisationIDToInt'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-24T13:55:26.5895014+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024125526_OrganisationIDToInt'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-24T13:55:26.5895017+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024125526_OrganisationIDToInt'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-24T13:55:26.5895019+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024125526_OrganisationIDToInt'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-24T13:55:26.5895022+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024125526_OrganisationIDToInt'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-24T13:55:26.5895024+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024125526_OrganisationIDToInt'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241024125526_OrganisationIDToInt', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024134320_PackagingMaterialWeightToDouble'
)
BEGIN
    DECLARE @var15 nvarchar(max);
    SELECT @var15 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[pom_data]') AND [c].[name] = N'packaging_material_weight');
    IF @var15 IS NOT NULL EXEC(N'ALTER TABLE [pom_data] DROP CONSTRAINT ' + @var15 + ';');
    ALTER TABLE [pom_data] ALTER COLUMN [packaging_material_weight] float NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024134320_PackagingMaterialWeightToDouble'
)
BEGIN
    DECLARE @var16 nvarchar(max);
    SELECT @var16 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[pom_data]') AND [c].[name] = N'packaging_material');
    IF @var16 IS NOT NULL EXEC(N'ALTER TABLE [pom_data] DROP CONSTRAINT ' + @var16 + ';');
    ALTER TABLE [pom_data] ALTER COLUMN [packaging_material] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024134320_PackagingMaterialWeightToDouble'
)
BEGIN
    DECLARE @var17 nvarchar(max);
    SELECT @var17 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_pom_data_detail]') AND [c].[name] = N'packaging_material_weight');
    IF @var17 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_pom_data_detail] DROP CONSTRAINT ' + @var17 + ';');
    ALTER TABLE [calculator_run_pom_data_detail] ALTER COLUMN [packaging_material_weight] float NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024134320_PackagingMaterialWeightToDouble'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-24T14:43:19.9617112+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024134320_PackagingMaterialWeightToDouble'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-24T14:43:19.9617118+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024134320_PackagingMaterialWeightToDouble'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-24T14:43:19.9617123+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024134320_PackagingMaterialWeightToDouble'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-24T14:43:19.9617128+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024134320_PackagingMaterialWeightToDouble'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-24T14:43:19.9617132+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241024134320_PackagingMaterialWeightToDouble'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241024134320_PackagingMaterialWeightToDouble', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE TABLE [cost_type] (
        [id] int NOT NULL IDENTITY,
        [code] nvarchar(400) NOT NULL,
        [name] nvarchar(400) NOT NULL,
        [description] nvarchar(2000) NULL,
        CONSTRAINT [PK_cost_type] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE TABLE [country] (
        [id] int NOT NULL IDENTITY,
        [code] nvarchar(400) NOT NULL,
        [name] nvarchar(400) NOT NULL,
        [description] nvarchar(2000) NULL,
        CONSTRAINT [PK_country] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE TABLE [material] (
        [id] int NOT NULL IDENTITY,
        [code] nvarchar(400) NOT NULL,
        [name] nvarchar(400) NOT NULL,
        [description] nvarchar(2000) NULL,
        CONSTRAINT [PK_material] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE TABLE [producer_detail] (
        [id] int NOT NULL IDENTITY,
        [producer_id] int NOT NULL,
        [subsidiary_id] nvarchar(400) NULL,
        [producer_name] nvarchar(400) NULL,
        [calculator_run_id] int NOT NULL,
        CONSTRAINT [PK_producer_detail] PRIMARY KEY ([id]),
        CONSTRAINT [FK_producer_detail_calculator_run_calculator_run_id] FOREIGN KEY ([calculator_run_id]) REFERENCES [calculator_run] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE TABLE [country_apportionment] (
        [id] int NOT NULL IDENTITY,
        [apportionment] decimal(18,2) NOT NULL,
        [country_id] int NOT NULL,
        [cost_type_id] int NOT NULL,
        [calculator_run_id] int NOT NULL,
        CONSTRAINT [PK_country_apportionment] PRIMARY KEY ([id]),
        CONSTRAINT [FK_country_apportionment_calculator_run_calculator_run_id] FOREIGN KEY ([calculator_run_id]) REFERENCES [calculator_run] ([id]) ON DELETE CASCADE,
        CONSTRAINT [FK_country_apportionment_cost_type_cost_type_id] FOREIGN KEY ([cost_type_id]) REFERENCES [cost_type] ([id]) ON DELETE CASCADE,
        CONSTRAINT [FK_country_apportionment_country_country_id] FOREIGN KEY ([country_id]) REFERENCES [country] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE TABLE [producer_reported_material] (
        [id] int NOT NULL IDENTITY,
        [material_id] int NOT NULL,
        [producer_detail_id] int NOT NULL,
        [packaging_type] nvarchar(400) NOT NULL,
        [packaging_tonnage] decimal(18,2) NOT NULL,
        CONSTRAINT [PK_producer_reported_material] PRIMARY KEY ([id]),
        CONSTRAINT [FK_producer_reported_material_material_material_id] FOREIGN KEY ([material_id]) REFERENCES [material] ([id]) ON DELETE CASCADE,
        CONSTRAINT [FK_producer_reported_material_producer_detail_producer_detail_id] FOREIGN KEY ([producer_detail_id]) REFERENCES [producer_detail] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-25T15:04:19.9291118+01:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-25T15:04:19.9291125+01:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-25T15:04:19.9291130+01:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-25T15:04:19.9291135+01:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-25T15:04:19.9291140+01:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE INDEX [IX_country_apportionment_calculator_run_id] ON [country_apportionment] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE INDEX [IX_country_apportionment_cost_type_id] ON [country_apportionment] ([cost_type_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE INDEX [IX_country_apportionment_country_id] ON [country_apportionment] ([country_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE INDEX [IX_producer_detail_calculator_run_id] ON [producer_detail] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE INDEX [IX_producer_reported_material_material_id] ON [producer_reported_material] ([material_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    CREATE INDEX [IX_producer_reported_material_producer_detail_id] ON [producer_reported_material] ([producer_detail_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241025140420_CalculationResultsTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241025140420_CalculationResultsTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028092305_CreateMasterDataForCalcResultsTables'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'code', N'name', N'description') AND [object_id] = OBJECT_ID(N'[cost_type]'))
        SET IDENTITY_INSERT [cost_type] ON;
    EXEC(N'INSERT INTO [cost_type] ([id], [code], [name], [description])
    VALUES (1, N''1'', N''Fee for LA Disposal Costs'', N''Fee for LA Disposal Costs''),
    (2, N''4'', N''LA Data Prep Charge'', N''LA Data Prep Charge'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'code', N'name', N'description') AND [object_id] = OBJECT_ID(N'[cost_type]'))
        SET IDENTITY_INSERT [cost_type] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028092305_CreateMasterDataForCalcResultsTables'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'code', N'name', N'description') AND [object_id] = OBJECT_ID(N'[country]'))
        SET IDENTITY_INSERT [country] ON;
    EXEC(N'INSERT INTO [country] ([id], [code], [name], [description])
    VALUES (1, N''ENG'', N''England'', N''England''),
    (2, N''WLS'', N''Wales'', N''Wales''),
    (3, N''SCT'', N''Scotland'', N''Scotland''),
    (4, N''NIR'', N''Northern Ireland'', N''Northern Ireland'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'code', N'name', N'description') AND [object_id] = OBJECT_ID(N'[country]'))
        SET IDENTITY_INSERT [country] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028092305_CreateMasterDataForCalcResultsTables'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'code', N'name', N'description') AND [object_id] = OBJECT_ID(N'[material]'))
        SET IDENTITY_INSERT [material] ON;
    EXEC(N'INSERT INTO [material] ([id], [code], [name], [description])
    VALUES (1, N''AL'', N''Aluminium'', N''Aluminium''),
    (2, N''FC'', N''Fibre composite'', N''Fibre composite''),
    (3, N''GL'', N''Glass'', N''Glass''),
    (4, N''PC'', N''Paper or card'', N''Paper or card''),
    (5, N''PL'', N''Plastic'', N''Plastic''),
    (6, N''ST'', N''Steel'', N''Steel''),
    (7, N''WD'', N''Wood'', N''Wood''),
    (8, N''OT'', N''Other materials'', N''Other materials'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'code', N'name', N'description') AND [object_id] = OBJECT_ID(N'[material]'))
        SET IDENTITY_INSERT [material] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028092305_CreateMasterDataForCalcResultsTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241028092305_CreateMasterDataForCalcResultsTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables'
)
BEGIN
    ALTER TABLE [pom_data] ADD [submission_period_desc] nvarchar(max) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [submission_period_desc] nvarchar(max) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables'
)
BEGIN
    ALTER TABLE [calculator_run_pom_data_detail] ADD [submission_period_desc] nvarchar(max) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [submission_period_desc] nvarchar(max) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-28T11:43:13.4928134+00:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-28T11:43:13.4928137+00:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-28T11:43:13.4928139+00:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-28T11:43:13.4928141+00:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-28T11:43:13.4928143+00:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241028114313_AddNewColumnSubmissionPeriodDescToPomAndOrganisationTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029110303_AddNewColumnParameterFileNameToDefaultParamSettingMasterTable'
)
BEGIN
    ALTER TABLE [default_parameter_setting_master] ADD [parameter_filename] nvarchar(256) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029110303_AddNewColumnParameterFileNameToDefaultParamSettingMasterTable'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-29T11:03:02.8507790+00:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029110303_AddNewColumnParameterFileNameToDefaultParamSettingMasterTable'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-29T11:03:02.8507797+00:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029110303_AddNewColumnParameterFileNameToDefaultParamSettingMasterTable'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-29T11:03:02.8507802+00:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029110303_AddNewColumnParameterFileNameToDefaultParamSettingMasterTable'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-29T11:03:02.8507808+00:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029110303_AddNewColumnParameterFileNameToDefaultParamSettingMasterTable'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-10-29T11:03:02.8507813+00:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241029110303_AddNewColumnParameterFileNameToDefaultParamSettingMasterTable'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241029110303_AddNewColumnParameterFileNameToDefaultParamSettingMasterTable', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241104130025_AddNewColumnLapcapFileNameToLapcapDataMaster'
)
BEGIN
    ALTER TABLE [lapcap_data_master] ADD [lapcap_filename] nvarchar(256) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241104130025_AddNewColumnLapcapFileNameToLapcapDataMaster'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-11-04T13:00:24.9889020+00:00''
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241104130025_AddNewColumnLapcapFileNameToLapcapDataMaster'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-11-04T13:00:24.9889023+00:00''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241104130025_AddNewColumnLapcapFileNameToLapcapDataMaster'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-11-04T13:00:24.9889025+00:00''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241104130025_AddNewColumnLapcapFileNameToLapcapDataMaster'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-11-04T13:00:24.9889027+00:00''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241104130025_AddNewColumnLapcapFileNameToLapcapDataMaster'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_at] = ''2024-11-04T13:00:24.9889029+00:00''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241104130025_AddNewColumnLapcapFileNameToLapcapDataMaster'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241104130025_AddNewColumnLapcapFileNameToLapcapDataMaster', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241114200611_RemoveCreateAtCalculatorRunClassification'
)
BEGIN
    DECLARE @var18 nvarchar(max);
    SELECT @var18 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_classification]') AND [c].[name] = N'created_at');
    IF @var18 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_classification] DROP CONSTRAINT ' + @var18 + ';');
    ALTER TABLE [calculator_run_classification] DROP COLUMN [created_at];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241114200611_RemoveCreateAtCalculatorRunClassification'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241114200611_RemoveCreateAtCalculatorRunClassification', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241114200729_UpdateOtherParamLapcap'
)
BEGIN
    update dbo.lapcap_data_template_master 
    set material = 'Other materials'
    where material like 'Other'

END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241114200729_UpdateOtherParamLapcap'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241114200729_UpdateOtherParamLapcap', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241115161403_AddPackagingTonnagePrecision'
)
BEGIN
    DECLARE @var19 nvarchar(max);
    SELECT @var19 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[producer_reported_material]') AND [c].[name] = N'packaging_tonnage');
    IF @var19 IS NOT NULL EXEC(N'ALTER TABLE [producer_reported_material] DROP CONSTRAINT ' + @var19 + ';');
    ALTER TABLE [producer_reported_material] ALTER COLUMN [packaging_tonnage] decimal(18,3) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241115161403_AddPackagingTonnagePrecision'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241115161403_AddPackagingTonnagePrecision', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241120130054_LapCapNorthernIrelandRename'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [country] = N''Northern Ireland''
    WHERE [unique_ref] = N''NI-AL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241120130054_LapCapNorthernIrelandRename'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [country] = N''Northern Ireland''
    WHERE [unique_ref] = N''NI-FC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241120130054_LapCapNorthernIrelandRename'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [country] = N''Northern Ireland''
    WHERE [unique_ref] = N''NI-GL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241120130054_LapCapNorthernIrelandRename'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [country] = N''Northern Ireland''
    WHERE [unique_ref] = N''NI-OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241120130054_LapCapNorthernIrelandRename'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [country] = N''Northern Ireland''
    WHERE [unique_ref] = N''NI-PC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241120130054_LapCapNorthernIrelandRename'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [country] = N''Northern Ireland''
    WHERE [unique_ref] = N''NI-PL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241120130054_LapCapNorthernIrelandRename'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [country] = N''Northern Ireland''
    WHERE [unique_ref] = N''NI-ST'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241120130054_LapCapNorthernIrelandRename'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [country] = N''Northern Ireland''
    WHERE [unique_ref] = N''NI-WD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241120130054_LapCapNorthernIrelandRename'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241120130054_LapCapNorthernIrelandRename', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241129145454_AddNewClassficationStatus'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'status', N'created_by') AND [object_id] = OBJECT_ID(N'[calculator_run_classification]'))
        SET IDENTITY_INSERT [calculator_run_classification] ON;
    EXEC(N'INSERT INTO [calculator_run_classification] ([status], [created_by])
    VALUES (N''DELETED'', N''System User'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'status', N'created_by') AND [object_id] = OBJECT_ID(N'[calculator_run_classification]'))
        SET IDENTITY_INSERT [calculator_run_classification] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20241129145454_AddNewClassficationStatus'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20241129145454_AddNewClassficationStatus', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250117164554_AllowNullSubmissionPeriodForPom'
)
BEGIN
    DECLARE @var20 nvarchar(max);
    SELECT @var20 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[pom_data]') AND [c].[name] = N'submission_period_desc');
    IF @var20 IS NOT NULL EXEC(N'ALTER TABLE [pom_data] DROP CONSTRAINT ' + @var20 + ';');
    ALTER TABLE [pom_data] ALTER COLUMN [submission_period_desc] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250117164554_AllowNullSubmissionPeriodForPom'
)
BEGIN
    DECLARE @var21 nvarchar(max);
    SELECT @var21 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[pom_data]') AND [c].[name] = N'submission_period');
    IF @var21 IS NOT NULL EXEC(N'ALTER TABLE [pom_data] DROP CONSTRAINT ' + @var21 + ';');
    ALTER TABLE [pom_data] ALTER COLUMN [submission_period] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250117164554_AllowNullSubmissionPeriodForPom'
)
BEGIN
    DECLARE @var22 nvarchar(max);
    SELECT @var22 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_pom_data_detail]') AND [c].[name] = N'submission_period_desc');
    IF @var22 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_pom_data_detail] DROP CONSTRAINT ' + @var22 + ';');
    ALTER TABLE [calculator_run_pom_data_detail] ALTER COLUMN [submission_period_desc] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250117164554_AllowNullSubmissionPeriodForPom'
)
BEGIN
    DECLARE @var23 nvarchar(max);
    SELECT @var23 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_pom_data_detail]') AND [c].[name] = N'submission_period');
    IF @var23 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_pom_data_detail] DROP CONSTRAINT ' + @var23 + ';');
    ALTER TABLE [calculator_run_pom_data_detail] ALTER COLUMN [submission_period] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250117164554_AllowNullSubmissionPeriodForPom'
)
BEGIN
    DECLARE @var24 nvarchar(max);
    SELECT @var24 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_organization_data_detail]') AND [c].[name] = N'submission_period_desc');
    IF @var24 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_organization_data_detail] DROP CONSTRAINT ' + @var24 + ';');
    ALTER TABLE [calculator_run_organization_data_detail] ALTER COLUMN [submission_period_desc] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250117164554_AllowNullSubmissionPeriodForPom'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250117164554_AllowNullSubmissionPeriodForPom', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250122092344_PomAndOrganisationProcedures'
)
BEGIN
    EXEC(N'CREATE PROCEDURE [dbo].[CreateRunPom]
    (
        -- Add the parameters for the stored procedure here
        @RunId int,
        @calendarYear varchar(400),
        @createdBy varchar(400)
    )
    AS
    BEGIN
        -- SET NOCOUNT ON added to prevent extra result sets from
        -- interfering with SELECT statements.
        SET NOCOUNT ON

        declare @DateNow datetime, @pomDataMasterid int
        SET @DateNow = GETDATE()

        declare @oldCalcRunPomMasterId int
        SET @oldCalcRunPomMasterId = (select top 1 id from dbo.calculator_run_pom_data_master order by id desc)
        Update calculator_run_pom_data_master SET effective_to = @DateNow WHERE id = @oldCalcRunPomMasterId

        INSERT into dbo.calculator_run_pom_data_master
            (calendar_year, created_at, created_by, effective_from, effective_to)
        values
            (@calendarYear, @DateNow, @createdBy, @DateNow, NULL)

        SET @pomDataMasterid = CAST(scope_identity() AS int);

        INSERT into dbo.calculator_run_pom_data_detail
            (calculator_run_pom_data_master_id,
            load_ts,
            organisation_id,
            packaging_activity,
            packaging_type,
            packaging_class,
            packaging_material,
            packaging_material_weight,
            submission_period,
            submission_period_desc,
            subsidiary_id)
        SELECT @pomDataMasterid,
            load_ts,
            organisation_id,
            packaging_activity,
            packaging_type,
            packaging_class,
            packaging_material,
            packaging_material_weight,
            submission_period,
            submission_period_desc,
            subsidiary_id
        from dbo.pom_data

        Update dbo.calculator_run Set calculator_run_pom_data_master_id = @pomDataMasterid where id = @RunId
    END')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250122092344_PomAndOrganisationProcedures'
)
BEGIN
    EXEC(N'CREATE PROCEDURE [dbo].[CreateRunOrganization]
    (
        -- Add the parameters for the stored procedure here
        @RunId int,
        @calendarYear varchar(400),
        @createdBy varchar(400)
    )
    AS
    BEGIN
        -- SET NOCOUNT ON added to prevent extra result sets from
        -- interfering with SELECT statements.
        SET NOCOUNT ON

        declare @DateNow datetime, @orgDataMasterid int
        SET @DateNow = GETDATE()

        declare @oldCalcRunOrgMasterId int
        SET @oldCalcRunOrgMasterId = (select top 1 id from dbo.calculator_run_organization_data_master order by id desc)
        Update calculator_run_organization_data_master SET effective_to = @DateNow WHERE id = @oldCalcRunOrgMasterId

        INSERT into dbo.calculator_run_organization_data_master
            (calendar_year, created_at, created_by, effective_from, effective_to)
        values
            (@calendarYear, @DateNow, @createdBy, @DateNow, NULL)

        SET @orgDataMasterid = CAST(scope_identity() AS int);

        INSERT into dbo.calculator_run_organization_data_detail
            (calculator_run_organization_data_master_id,
            load_ts,
            organisation_id,
            organisation_name,
            submission_period_desc,
            subsidiary_id)
        SELECT @orgDataMasterid,
            load_ts,
            organisation_id,
            organisation_name,
            submission_period_desc,
            subsidiary_id
        from dbo.organisation_data

        Update dbo.calculator_run Set calculator_run_organization_data_master_id = @orgDataMasterid where id = @RunId
    END')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250122092344_PomAndOrganisationProcedures'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250122092344_PomAndOrganisationProcedures', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250123134310_AddCalculatorRunCsvFileMetadata'
)
BEGIN
    CREATE TABLE [calculator_run_csvfile_metadata] (
        [id] int NOT NULL IDENTITY,
        [filename] nvarchar(400) NOT NULL,
        [blob_uri] nvarchar(2000) NOT NULL,
        [calculator_run_id] int NOT NULL,
        CONSTRAINT [PK_calculator_run_csvfile_metadata] PRIMARY KEY ([id]),
        CONSTRAINT [FK_calculator_run_csvfile_metadata_calculator_run_calculator_run_id] FOREIGN KEY ([calculator_run_id]) REFERENCES [calculator_run] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250123134310_AddCalculatorRunCsvFileMetadata'
)
BEGIN
    CREATE INDEX [IX_calculator_run_csvfile_metadata_calculator_run_id] ON [calculator_run_csvfile_metadata] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250123134310_AddCalculatorRunCsvFileMetadata'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250123134310_AddCalculatorRunCsvFileMetadata', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250205150405_AddSubmissionPeriodLookup'
)
BEGIN
    CREATE TABLE [submission_period_lookup] (
        [submission_period] nvarchar(400) NOT NULL,
        [submission_period_desc] nvarchar(400) NOT NULL,
        [start_date] datetime2 NOT NULL,
        [end_date] datetime2 NOT NULL,
        [days_in_submission_period] int NOT NULL,
        [days_in_whole_period] int NOT NULL,
        [scaleup_factor] decimal(16,12) NOT NULL,
        CONSTRAINT [PK_submission_period_lookup] PRIMARY KEY ([submission_period])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250205150405_AddSubmissionPeriodLookup'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] ON;
    EXEC(N'INSERT INTO [submission_period_lookup] ([submission_period], [submission_period_desc], [start_date], [end_date], [days_in_submission_period], [days_in_whole_period], [scaleup_factor])
    VALUES (N''2024-P1'', N''January to June 2024'', ''2024-01-01T00:00:00.0000000+00:00'', ''2024-06-30T23:59:59.0000000+01:00'', 182, 182, 1.0),
    (N''2024-P2'', N''April to June 2024'', ''2024-04-01T00:00:00.0000000+01:00'', ''2024-06-30T23:59:59.0000000+01:00'', 91, 182, 2.0),
    (N''2024-P3'', N''May to June 2024'', ''2024-05-01T00:00:00.0000000+01:00'', ''2024-06-30T23:59:59.0000000+01:00'', 61, 182, 2.983606557377),
    (N''2024-P4'', N''July to December 2024'', ''2024-07-01T00:00:00.0000000+01:00'', ''2024-12-31T23:59:59.0000000+00:00'', 184, 184, 1.0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250205150405_AddSubmissionPeriodLookup'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250205150405_AddSubmissionPeriodLookup', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318112342_AddFinancialYearTable'
)
BEGIN
    DECLARE @var25 nvarchar(max);
    SELECT @var25 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[lapcap_data_master]') AND [c].[name] = N'projection_year');
    IF @var25 IS NOT NULL EXEC(N'ALTER TABLE [lapcap_data_master] DROP CONSTRAINT ' + @var25 + ';');
    ALTER TABLE [lapcap_data_master] ALTER COLUMN [projection_year] nvarchar(450) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318112342_AddFinancialYearTable'
)
BEGIN
    DECLARE @var26 nvarchar(max);
    SELECT @var26 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[default_parameter_setting_master]') AND [c].[name] = N'parameter_year');
    IF @var26 IS NOT NULL EXEC(N'ALTER TABLE [default_parameter_setting_master] DROP CONSTRAINT ' + @var26 + ';');
    ALTER TABLE [default_parameter_setting_master] ALTER COLUMN [parameter_year] nvarchar(450) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318112342_AddFinancialYearTable'
)
BEGIN
    DECLARE @var27 nvarchar(max);
    SELECT @var27 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run]') AND [c].[name] = N'financial_year');
    IF @var27 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run] DROP CONSTRAINT ' + @var27 + ';');
    ALTER TABLE [calculator_run] ALTER COLUMN [financial_year] nvarchar(450) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318112342_AddFinancialYearTable'
)
BEGIN
    CREATE TABLE [calculator_run_financial_years] (
        [financial_Year] nvarchar(450) NOT NULL,
        [description] nvarchar(max) NULL,
        CONSTRAINT [PK_calculator_run_financial_years] PRIMARY KEY ([financial_Year])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318112342_AddFinancialYearTable'
)
BEGIN
    CREATE INDEX [IX_lapcap_data_master_projection_year] ON [lapcap_data_master] ([projection_year]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318112342_AddFinancialYearTable'
)
BEGIN
    CREATE INDEX [IX_default_parameter_setting_master_parameter_year] ON [default_parameter_setting_master] ([parameter_year]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318112342_AddFinancialYearTable'
)
BEGIN
    CREATE INDEX [IX_calculator_run_financial_year] ON [calculator_run] ([financial_year]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318112342_AddFinancialYearTable'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250318112342_AddFinancialYearTable', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318130352_FinancialYearMigrations'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year], [description])
    VALUES (N''2023-24'', NULL)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318130352_FinancialYearMigrations'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year], [description])
    VALUES (N''2024-25'', NULL)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318130352_FinancialYearMigrations'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year], [description])
    VALUES (N''2025-26'', NULL)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318130352_FinancialYearMigrations'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year], [description])
    VALUES (N''2026-27'', NULL)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318130352_FinancialYearMigrations'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year], [description])
    VALUES (N''2027-28'', NULL)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318130352_FinancialYearMigrations'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year], [description])
    VALUES (N''2028-29'', NULL)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318130352_FinancialYearMigrations'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year], [description])
    VALUES (N''2029-30'', NULL)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318130352_FinancialYearMigrations'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year], [description])
    VALUES (N''2030-31'', NULL)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year', N'description') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250318130352_FinancialYearMigrations'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250318130352_FinancialYearMigrations', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250319095159_AddFinancialYearForeignKeys'
)
BEGIN
    ALTER TABLE [calculator_run] ADD CONSTRAINT [FK_calculator_run_calculator_run_financial_years_financial_year] FOREIGN KEY ([financial_year]) REFERENCES [calculator_run_financial_years] ([financial_Year]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250319095159_AddFinancialYearForeignKeys'
)
BEGIN
    ALTER TABLE [default_parameter_setting_master] ADD CONSTRAINT [FK_default_parameter_setting_master_calculator_run_financial_years_parameter_year] FOREIGN KEY ([parameter_year]) REFERENCES [calculator_run_financial_years] ([financial_Year]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250319095159_AddFinancialYearForeignKeys'
)
BEGIN
    ALTER TABLE [lapcap_data_master] ADD CONSTRAINT [FK_lapcap_data_master_calculator_run_financial_years_projection_year] FOREIGN KEY ([projection_year]) REFERENCES [calculator_run_financial_years] ([financial_Year]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250319095159_AddFinancialYearForeignKeys'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250319095159_AddFinancialYearForeignKeys', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250424155648_AddingHasBillingFileGeneratedColumn'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [HasBillingFileGenerated] bit NOT NULL DEFAULT CAST(0 AS bit);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250424155648_AddingHasBillingFileGeneratedColumn'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250424155648_AddingHasBillingFileGeneratedColumn', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250427142501_AddNewRunClassification'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'status', N'created_by') AND [object_id] = OBJECT_ID(N'[calculator_run_classification]'))
        SET IDENTITY_INSERT [calculator_run_classification] ON;
    EXEC(N'INSERT INTO [calculator_run_classification] ([status], [created_by])
    VALUES (N''INITIAL RUN COMPLETED'', N''System User'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'status', N'created_by') AND [object_id] = OBJECT_ID(N'[calculator_run_classification]'))
        SET IDENTITY_INSERT [calculator_run_classification] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250427142501_AddNewRunClassification'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250427142501_AddNewRunClassification', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250428101935_AddNewRunClassifications'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'status', N'created_by') AND [object_id] = OBJECT_ID(N'[calculator_run_classification]'))
        SET IDENTITY_INSERT [calculator_run_classification] ON;
    EXEC(N'INSERT INTO [calculator_run_classification] ([status], [created_by])
    VALUES (N''INITIAL RUN'', N''Test user''),
    (N''INTERIM RE-CALCULATION RUN'', N''Test user''),
    (N''FINAL RUN'', N''Test user''),
    (N''FINAL RE-CALCULATION RUN'', N''Test user'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'status', N'created_by') AND [object_id] = OBJECT_ID(N'[calculator_run_classification]'))
        SET IDENTITY_INSERT [calculator_run_classification] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250428101935_AddNewRunClassifications'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [status] = N''TEST RUN''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250428101935_AddNewRunClassifications'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250428101935_AddNewRunClassifications', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507155935_AddCalculatorRunBillingFileMetadataTable'
)
BEGIN
    CREATE TABLE [calculator_run_billing_file_metadata] (
        [id] int NOT NULL IDENTITY,
        [billing_csv_filename] nvarchar(400) NULL,
        [billing_json_filename] nvarchar(400) NULL,
        [billing_file_created_date] datetime2 NOT NULL,
        [billing_file_created_by] nvarchar(400) NOT NULL,
        [billing_file_authorised_date] datetime2 NULL,
        [billing_file_authorised_by] nvarchar(400) NULL,
        [calculator_run_id] int NOT NULL,
        CONSTRAINT [PK_calculator_run_billing_file_metadata] PRIMARY KEY ([id]),
        CONSTRAINT [FK_calculator_run_billing_file_metadata_calculator_run_calculator_run_id] FOREIGN KEY ([calculator_run_id]) REFERENCES [calculator_run] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507155935_AddCalculatorRunBillingFileMetadataTable'
)
BEGIN
    CREATE INDEX [IX_calculator_run_billing_file_metadata_calculator_run_id] ON [calculator_run_billing_file_metadata] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250507155935_AddCalculatorRunBillingFileMetadataTable'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250507155935_AddCalculatorRunBillingFileMetadataTable', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250509113737_AddTradingName'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [trading_name] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250509113737_AddTradingName'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [trading_name] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250509113737_AddTradingName'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250509113737_AddTradingName', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250516101138_AddTradingNameToProducerDetail'
)
BEGIN
    ALTER TABLE [producer_detail] ADD [trading_name] nvarchar(4000) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250516101138_AddTradingNameToProducerDetail'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250516101138_AddTradingNameToProducerDetail', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250516101257_UpdateOrganisationSproc'
)
BEGIN

                    IF OBJECT_ID(N'[dbo].[CreateRunOrganization]', N'P') IS NOT NULL
                        DROP PROCEDURE [dbo].[CreateRunOrganization]
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250516101257_UpdateOrganisationSproc'
)
BEGIN

                    DECLARE @Sql NVARCHAR(MAX)
                    SET @Sql = N'
                    CREATE PROCEDURE [dbo].[CreateRunOrganization]
                    (
                        @RunId int,
                        @calendarYear varchar(400),
                        @createdBy varchar(400)
                    )
                    AS
                    BEGIN
                        SET NOCOUNT ON

                        declare @DateNow datetime, @orgDataMasterid int
                        SET @DateNow = GETDATE()

                        declare @oldCalcRunOrgMasterId int
                        SET @oldCalcRunOrgMasterId = (select top 1 id from dbo.calculator_run_organization_data_master order by id desc)

                        Update calculator_run_organization_data_master SET effective_to = @DateNow WHERE id = @oldCalcRunOrgMasterId

                        INSERT into dbo.calculator_run_organization_data_master
                        (calendar_year, created_at, created_by, effective_from, effective_to)
                        values
                        (@calendarYear, @DateNow, @createdBy, @DateNow, NULL)

                        SET @orgDataMasterid  = CAST(scope_identity() AS int);

                        INSERT 
                        into 
                            dbo.calculator_run_organization_data_detail
                            (calculator_run_organization_data_master_id, 
                                load_ts,
                                organisation_id,
                                organisation_name,
                                trading_name,
                                submission_period_desc,
                                subsidiary_id)
                        SELECT  @orgDataMasterid, 
                                load_ts,
                                organisation_id,
                                organisation_name,
                                trading_name,
                                submission_period_desc,
                                subsidiary_id  
                                from 
                                dbo.organisation_data

                        Update dbo.calculator_run Set calculator_run_organization_data_master_id = @orgDataMasterid where id = @RunId

                    END'
                    EXEC(@Sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250516101257_UpdateOrganisationSproc'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250516101257_UpdateOrganisationSproc', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250521145003_AddProducerInvoicedMaterialNetTonnage'
)
BEGIN
    CREATE TABLE [producer_invoiced_material_net_tonnage] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [material_id] int NOT NULL,
        [producer_id] int NOT NULL,
        [invoiced_net_tonnage] decimal(18,2) NULL,
        CONSTRAINT [PK_producer_invoiced_material_net_tonnage] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250521145003_AddProducerInvoicedMaterialNetTonnage'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250521145003_AddProducerInvoicedMaterialNetTonnage', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250521145147_AddProducerDesignatedRunInvoiceInstruction'
)
BEGIN
    CREATE TABLE [producer_designated_run_invoice_instruction] (
        [id] int NOT NULL IDENTITY,
        [producer_id] int NOT NULL,
        [calculator_run_id] int NOT NULL,
        [current_year_invoiced_total_after_this_run] decimal(18,2) NULL,
        [invoice_amount] decimal(18,2) NULL,
        [outstanding_balance] decimal(18,2) NULL,
        [billing_instruction_id] nvarchar(4000) NULL,
        [instruction_confirmed_date] datetime2 NULL,
        [instruction_confirmed_by] nvarchar(4000) NULL,
        CONSTRAINT [PK_producer_designated_run_invoice_instruction] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250521145147_AddProducerDesignatedRunInvoiceInstruction'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250521145147_AddProducerDesignatedRunInvoiceInstruction', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250521145341_AddProducerResultFileSuggestedBillingInstruction'
)
BEGIN
    CREATE TABLE [producer_resultfile_suggested_billing_instruction] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [producer_id] int NOT NULL,
        [total_producer_bill_with_bad_debt] decimal(18,2) NOT NULL,
        [current_year_invoice_total_to_date] decimal(18,2) NULL,
        [tonnage_change_since_last_invoice] nvarchar(4000) NULL,
        [amount_liability_difference_calc_vs_prev] decimal(18,2) NULL,
        [material_pound_threshold_breached] nvarchar(4000) NULL,
        [tonnage_pound_threshold_breached] nvarchar(4000) NULL,
        [percentage_liability_difference_calc_vs_prev] decimal(18,2) NULL,
        [material_percentage_threshold_breached] nvarchar(4000) NULL,
        [tonnage_percentage_threshold_breached] nvarchar(4000) NULL,
        [suggested_billing_instruction] nvarchar(4000) NOT NULL,
        [suggested_invoice_amount] decimal(18,2) NOT NULL,
        [billing_instruction_accept_reject] nvarchar(4000) NULL,
        [reason_for_rejection] nvarchar(4000) NULL,
        [last_modified_accept_reject_by] nvarchar(4000) NULL,
        [last_modified_accept_reject] datetime2 NULL,
        CONSTRAINT [PK_producer_resultfile_suggested_billing_instruction] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250521145341_AddProducerResultFileSuggestedBillingInstruction'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250521145341_AddProducerResultFileSuggestedBillingInstruction', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250522093001_AddProducerDesignatedRunHistoryRelationships'
)
BEGIN
    CREATE INDEX [IX_producer_resultfile_suggested_billing_instruction_calculator_run_id] ON [producer_resultfile_suggested_billing_instruction] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250522093001_AddProducerDesignatedRunHistoryRelationships'
)
BEGIN
    CREATE INDEX [IX_producer_invoiced_material_net_tonnage_calculator_run_id] ON [producer_invoiced_material_net_tonnage] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250522093001_AddProducerDesignatedRunHistoryRelationships'
)
BEGIN
    CREATE INDEX [IX_producer_invoiced_material_net_tonnage_material_id] ON [producer_invoiced_material_net_tonnage] ([material_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250522093001_AddProducerDesignatedRunHistoryRelationships'
)
BEGIN
    CREATE INDEX [IX_producer_designated_run_invoice_instruction_calculator_run_id] ON [producer_designated_run_invoice_instruction] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250522093001_AddProducerDesignatedRunHistoryRelationships'
)
BEGIN
    ALTER TABLE [producer_designated_run_invoice_instruction] ADD CONSTRAINT [FK_producer_designated_run_invoice_instruction_calculator_run_calculator_run_id] FOREIGN KEY ([calculator_run_id]) REFERENCES [calculator_run] ([id]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250522093001_AddProducerDesignatedRunHistoryRelationships'
)
BEGIN
    ALTER TABLE [producer_invoiced_material_net_tonnage] ADD CONSTRAINT [FK_producer_invoiced_material_net_tonnage_calculator_run_calculator_run_id] FOREIGN KEY ([calculator_run_id]) REFERENCES [calculator_run] ([id]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250522093001_AddProducerDesignatedRunHistoryRelationships'
)
BEGIN
    ALTER TABLE [producer_invoiced_material_net_tonnage] ADD CONSTRAINT [FK_producer_invoiced_material_net_tonnage_material_material_id] FOREIGN KEY ([material_id]) REFERENCES [material] ([id]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250522093001_AddProducerDesignatedRunHistoryRelationships'
)
BEGIN
    ALTER TABLE [producer_resultfile_suggested_billing_instruction] ADD CONSTRAINT [FK_producer_resultfile_suggested_billing_instruction_calculator_run_calculator_run_id] FOREIGN KEY ([calculator_run_id]) REFERENCES [calculator_run] ([id]) ON DELETE CASCADE;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250522093001_AddProducerDesignatedRunHistoryRelationships'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250522093001_AddProducerDesignatedRunHistoryRelationships', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250620144219_AddNewColumnIsBillingFileGenerating'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [is_billing_file_generating] bit NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250620144219_AddNewColumnIsBillingFileGenerating'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250620144219_AddNewColumnIsBillingFileGenerating', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250709123908_RemoveColumnHasBillingFileGenerated'
)
BEGIN
    DECLARE @var28 nvarchar(max);
    SELECT @var28 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run]') AND [c].[name] = N'HasBillingFileGenerated');
    IF @var28 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run] DROP CONSTRAINT ' + @var28 + ';');
    ALTER TABLE [calculator_run] DROP COLUMN [HasBillingFileGenerated];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250709123908_RemoveColumnHasBillingFileGenerated'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250709123908_RemoveColumnHasBillingFileGenerated', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250717154431_DeleteFinancialYearsData'
)
BEGIN
    EXEC(N'DELETE FROM [calculator_run_financial_years]
    WHERE [financial_Year] = N''2026-27'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250717154431_DeleteFinancialYearsData'
)
BEGIN
    EXEC(N'DELETE FROM [calculator_run_financial_years]
    WHERE [financial_Year] = N''2027-28'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250717154431_DeleteFinancialYearsData'
)
BEGIN
    EXEC(N'DELETE FROM [calculator_run_financial_years]
    WHERE [financial_Year] = N''2028-29'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250717154431_DeleteFinancialYearsData'
)
BEGIN
    EXEC(N'DELETE FROM [calculator_run_financial_years]
    WHERE [financial_Year] = N''2029-30'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250717154431_DeleteFinancialYearsData'
)
BEGIN
    EXEC(N'DELETE FROM [calculator_run_financial_years]
    WHERE [financial_Year] = N''2030-31'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250717154431_DeleteFinancialYearsData'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250717154431_DeleteFinancialYearsData', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721090348_AddNewPostInitialStatuses'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'created_by', N'status') AND [object_id] = OBJECT_ID(N'[calculator_run_classification]'))
        SET IDENTITY_INSERT [calculator_run_classification] ON;
    EXEC(N'INSERT INTO [calculator_run_classification] ([id], [created_by], [status])
    VALUES (12, N''System User'', N''INTERIM RE-CALCULATION RUN COMPLETED''),
    (13, N''System User'', N''FINAL RE-CALCULATION RUN COMPLETED''),
    (14, N''System User'', N''FINAL RUN COMPLETED'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'created_by', N'status') AND [object_id] = OBJECT_ID(N'[calculator_run_classification]'))
        SET IDENTITY_INSERT [calculator_run_classification] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721090348_AddNewPostInitialStatuses'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250721090348_AddNewPostInitialStatuses', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721154526_AddFunctionGetInvoiceAmount'
)
BEGIN
    IF OBJECT_ID(N'[dbo].[GetInvoiceAmount]', 'FN') IS NOT NULL
        DROP FUNCTION [dbo].[GetInvoiceAmount]
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721154526_AddFunctionGetInvoiceAmount'
)
BEGIN
    declare @sql nvarchar(max)
    SET @sql = N'
    CREATE FUNCTION [dbo].[GetInvoiceAmount] ( 
        @billingInstructionAcceptReject VARCHAR(250),
        @suggestedBillingInstruction    VARCHAR(250),
        @totalProducerBillWithBadDebtProvision DECIMAL(18,2),
        @LiabilityDifference           DECIMAL(18,2)
    )
    RETURNS DECIMAL(18,2)
    AS
    BEGIN
        IF @billingInstructionAcceptReject <> ''Accepted''
            RETURN NULL;

        RETURN 
            CASE 
                WHEN @suggestedBillingInstruction IN (''INITIAL'', ''REBILL'') THEN @totalProducerBillWithBadDebtProvision
                WHEN @suggestedBillingInstruction = ''DELTA'' THEN @LiabilityDifference
                ELSE NULL
            END;
    END'

    EXEC(@sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721154526_AddFunctionGetInvoiceAmount'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250721154526_AddFunctionGetInvoiceAmount', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721161113_GetCurrentYearInvoicedTotalAfterThisRun'
)
BEGIN
    IF OBJECT_ID(N'[dbo].[GetCurrentYearInvoicedTotalAfterThisRun]', 'FN') IS NOT NULL  
    DROP FUNCTION [dbo].GetCurrentYearInvoicedTotalAfterThisRun
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721161113_GetCurrentYearInvoicedTotalAfterThisRun'
)
BEGIN
    DECLARE @sql NVARCHAR(MAX) 
    SET @sql = N'CREATE FUNCTION [dbo].[GetCurrentYearInvoicedTotalAfterThisRun] ( 
        @billingInstructionAcceptReject      VARCHAR(250),
        @suggestedBillingInstruction         VARCHAR(250),
        @currentYearInvoicedTotalToDate      DECIMAL(18,2),
        @invoiceAmount                       DECIMAL(18,2)
    )
    RETURNS DECIMAL(18,2)
    AS
    BEGIN
        -- Rule 1: Cancelled instruction always returns NULL
        IF @suggestedBillingInstruction = ''CANCEL''
            RETURN NULL;

        -- Rule 2: Rejected INITIAL returns NULL
        IF @billingInstructionAcceptReject = ''Rejected'' AND @suggestedBillingInstruction = ''INITIAL''
            RETURN NULL;

        -- Rule 3: Rejected (but not INITIAL) returns current total as-is
        IF @billingInstructionAcceptReject = ''Rejected''
            RETURN ISNULL(@currentYearInvoicedTotalToDate, 0);

        -- Rule 4: Accepted or any other case adds invoice amount
        RETURN ISNULL(@currentYearInvoicedTotalToDate, 0) + ISNULL(@invoiceAmount, 0);
    END'
    EXEC(@sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721161113_GetCurrentYearInvoicedTotalAfterThisRun'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250721161113_GetCurrentYearInvoicedTotalAfterThisRun', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721161345_GetOutstandingBalance'
)
BEGIN
    IF OBJECT_ID(N'[dbo].[GetOutstandingBalance]', 'FN') IS NOT NULL  
    DROP FUNCTION [dbo].GetOutstandingBalance
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721161345_GetOutstandingBalance'
)
BEGIN
    DECLARE @sql NVARCHAR(MAX) 
    SET @sql = N'CREATE FUNCTION [dbo].[GetOutstandingBalance] (
        @billingInstructionAcceptReject        VARCHAR(250),
        @suggestedBillingInstruction           VARCHAR(250),
        @totalProducerBillWithBadDebtProvision DECIMAL(18,2),
        @LiabilityDifference                   DECIMAL(18,2)
    )
    RETURNS DECIMAL(18,2)
    AS
    BEGIN
        RETURN 
            CASE 
                WHEN @billingInstructionAcceptReject <> ''Accepted'' AND @suggestedBillingInstruction = ''INITIAL''
                    THEN @totalProducerBillWithBadDebtProvision

                WHEN @billingInstructionAcceptReject <> ''Accepted''
                    THEN @LiabilityDifference

                ELSE NULL
            END;
    END'
    EXEC(@sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721161345_GetOutstandingBalance'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250721161345_GetOutstandingBalance', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721161415_GetInvoiceDetailsAtProducerLevel'
)
BEGIN
    IF OBJECT_ID(N'[dbo].[InsertInvoiceDetailsAtProducerLevel]', 'P') IS NOT NULL  
    DROP PROCEDURE [dbo].[InsertInvoiceDetailsAtProducerLevel];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721161415_GetInvoiceDetailsAtProducerLevel'
)
BEGIN
    DECLARE @sql NVARCHAR(MAX) 
    SET @sql = N'CREATE PROCEDURE [dbo].[InsertInvoiceDetailsAtProducerLevel]
    (
        @instructionConfirmedBy NVARCHAR(4000),
        @instructionConfirmedDate DATETIME2(7),
        @calculatorRunID INT
    )
    AS
    BEGIN
        SET NOCOUNT OFF
        -- Temp table to hold calculated values
        CREATE TABLE #CalculatedValues (
            calculator_run_id INT,
            producer_id INT,
            total_producer_bill_with_bad_debt DECIMAL(18,2),
            current_year_invoice_total_to_date DECIMAL(18,2),
            amount_liability_difference_calc_vs_prev DECIMAL(18,2),
            suggested_billing_instruction NVARCHAR(4000),
            billing_instruction_accept_reject NVARCHAR(4000),
            invoice_amount DECIMAL(18,2),
            instruction_confirmed_by NVARCHAR(4000),
            instruction_confirmed_date DATETIME2(7),
            billing_instruction_id NVARCHAR(4000)
        );

        -- Insert into temp table
        INSERT INTO #CalculatedValues
        SELECT 
            prsbi.calculator_run_id,
            prsbi.producer_id,
            prsbi.total_producer_bill_with_bad_debt, 
            prsbi.current_year_invoice_total_to_date,
            prsbi.amount_liability_difference_calc_vs_prev,
            prsbi.suggested_billing_instruction,
            prsbi.billing_instruction_accept_reject,
            dbo.GetInvoiceAmount(
                prsbi.billing_instruction_accept_reject,
                prsbi.suggested_billing_instruction,
                prsbi.total_producer_bill_with_bad_debt,
                prsbi.amount_liability_difference_calc_vs_prev
            ) AS invoice_amount,
            @instructionConfirmedBy AS instruction_confirmed_by,
            @instructionConfirmedDate AS instruction_confirmed_date,
            CONCAT(prsbi.calculator_run_id, ''-'', prsbi.producer_id) AS billing_instruction_id
        FROM dbo.producer_resultfile_suggested_billing_instruction AS prsbi
        WHERE prsbi.calculator_run_id = @calculatorRunID AND LOWER(prsbi.billing_instruction_accept_reject) = ''accepted'';

        -- First SELECT using the temp table
    	INSERT INTO [dbo].[producer_designated_run_invoice_instruction] (
    		producer_id,
    		calculator_run_id,
    		current_year_invoiced_total_after_this_run,
    		invoice_amount,
    		outstanding_balance,
    		billing_instruction_id,
    		instruction_confirmed_date,
    		instruction_confirmed_by
    		)
    			SELECT 
    				cv.producer_id,
    				cv.calculator_run_id,
    				dbo.GetCurrentYearInvoicedTotalAfterThisRun(
    					cv.billing_instruction_accept_reject,
    					cv.suggested_billing_instruction,
    					cv.current_year_invoice_total_to_date,
    					cv.invoice_amount
    				) AS current_year_invoiced_total_after_this_run,
    				cv.invoice_amount,
    				dbo.GetOutstandingBalance(
    					cv.billing_instruction_accept_reject,
    					cv.suggested_billing_instruction,
    					cv.total_producer_bill_with_bad_debt,
    					cv.amount_liability_difference_calc_vs_prev
    				) AS outstanding_balance,
    				cv.billing_instruction_id,
    				cv.instruction_confirmed_date,
    				cv.instruction_confirmed_by			
    			FROM #CalculatedValues AS cv;

        DROP TABLE #CalculatedValues;
    END'
    EXEC(@sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250721161415_GetInvoiceDetailsAtProducerLevel'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250721161415_GetInvoiceDetailsAtProducerLevel', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250723131102_MarkInitialRunsAsDeleted'
)
BEGIN
    EXEC(N'update dbo.calculator_run SET calculator_run_classification_id  = 6 where calculator_run_classification_id in (7,8)')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250723131102_MarkInitialRunsAsDeleted'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250723131102_MarkInitialRunsAsDeleted', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250723132540_UpdateInvoiceNetTonnageColumnPrecision'
)
BEGIN
    DECLARE @var29 nvarchar(max);
    SELECT @var29 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[producer_invoiced_material_net_tonnage]') AND [c].[name] = N'invoiced_net_tonnage');
    IF @var29 IS NOT NULL EXEC(N'ALTER TABLE [producer_invoiced_material_net_tonnage] DROP CONSTRAINT ' + @var29 + ';');
    ALTER TABLE [producer_invoiced_material_net_tonnage] ALTER COLUMN [invoiced_net_tonnage] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250723132540_UpdateInvoiceNetTonnageColumnPrecision'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250723132540_UpdateInvoiceNetTonnageColumnPrecision', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250723143822_AddFinancialYears'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year])
    VALUES (N''2026-27'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250723143822_AddFinancialYears'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year])
    VALUES (N''2027-28'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250723143822_AddFinancialYears'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year])
    VALUES (N''2028-29'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250723143822_AddFinancialYears'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year])
    VALUES (N''2029-30'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250723143822_AddFinancialYears'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] ON;
    EXEC(N'INSERT INTO [calculator_run_financial_years] ([financial_Year])
    VALUES (N''2030-31'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'financial_Year') AND [object_id] = OBJECT_ID(N'[calculator_run_financial_years]'))
        SET IDENTITY_INSERT [calculator_run_financial_years] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250723143822_AddFinancialYears'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250723143822_AddFinancialYears', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250724153138_UpdateNetTonnagePrecision'
)
BEGIN
    DECLARE @var30 nvarchar(max);
    SELECT @var30 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[producer_invoiced_material_net_tonnage]') AND [c].[name] = N'invoiced_net_tonnage');
    IF @var30 IS NOT NULL EXEC(N'ALTER TABLE [producer_invoiced_material_net_tonnage] DROP CONSTRAINT ' + @var30 + ';');
    ALTER TABLE [producer_invoiced_material_net_tonnage] ALTER COLUMN [invoiced_net_tonnage] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250724153138_UpdateNetTonnagePrecision'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250724153138_UpdateNetTonnagePrecision', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250725133129_AlterInsertInvoiceDetails'
)
BEGIN
    IF OBJECT_ID(N'[dbo].[InsertInvoiceDetailsAtProducerLevel]', 'P') IS NOT NULL  
    DROP PROCEDURE [dbo].[InsertInvoiceDetailsAtProducerLevel];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250725133129_AlterInsertInvoiceDetails'
)
BEGIN
    DECLARE @sql NVARCHAR(MAX) 
    SET @sql = N'CREATE PROCEDURE [dbo].[InsertInvoiceDetailsAtProducerLevel]
        (
            @instructionConfirmedBy NVARCHAR(4000),
            @instructionConfirmedDate DATETIME2(7),
            @calculatorRunID INT
        )
        AS
        BEGIN
            SET NOCOUNT OFF
            -- Temp table to hold calculated values
            CREATE TABLE #CalculatedValues (
                calculator_run_id INT,
                producer_id INT,
                total_producer_bill_with_bad_debt DECIMAL(18,2),
                current_year_invoice_total_to_date DECIMAL(18,2),
                amount_liability_difference_calc_vs_prev DECIMAL(18,2),
                suggested_billing_instruction NVARCHAR(4000),
                billing_instruction_accept_reject NVARCHAR(4000),
                invoice_amount DECIMAL(18,2),
                instruction_confirmed_by NVARCHAR(4000),
                instruction_confirmed_date DATETIME2(7),
                billing_instruction_id NVARCHAR(4000)
            );

            -- Insert into temp table
            INSERT INTO #CalculatedValues
            SELECT 
                prsbi.calculator_run_id,
                prsbi.producer_id,
                prsbi.total_producer_bill_with_bad_debt, 
                prsbi.current_year_invoice_total_to_date,
                prsbi.amount_liability_difference_calc_vs_prev,
                prsbi.suggested_billing_instruction,
                prsbi.billing_instruction_accept_reject,
                dbo.GetInvoiceAmount(
                    prsbi.billing_instruction_accept_reject,
                    prsbi.suggested_billing_instruction,
                    prsbi.total_producer_bill_with_bad_debt,
                    prsbi.amount_liability_difference_calc_vs_prev
                ) AS invoice_amount,
                @instructionConfirmedBy AS instruction_confirmed_by,
                @instructionConfirmedDate AS instruction_confirmed_date,
                CONCAT(prsbi.calculator_run_id, ''-'', prsbi.producer_id) AS billing_instruction_id
            FROM dbo.producer_resultfile_suggested_billing_instruction AS prsbi
            WHERE prsbi.calculator_run_id = @calculatorRunID

            -- First SELECT using the temp table
        	INSERT INTO [dbo].[producer_designated_run_invoice_instruction] (
        		producer_id,
        		calculator_run_id,
        		current_year_invoiced_total_after_this_run,
        		invoice_amount,
        		outstanding_balance,
        		billing_instruction_id,
        		instruction_confirmed_date,
        		instruction_confirmed_by
        		)
        			SELECT 
        				cv.producer_id,
        				cv.calculator_run_id,
        				dbo.GetCurrentYearInvoicedTotalAfterThisRun(
        					cv.billing_instruction_accept_reject,
        					cv.suggested_billing_instruction,
        					cv.current_year_invoice_total_to_date,
        					cv.invoice_amount
        				) AS current_year_invoiced_total_after_this_run,
        				cv.invoice_amount,
        				dbo.GetOutstandingBalance(
        					cv.billing_instruction_accept_reject,
        					cv.suggested_billing_instruction,
        					cv.total_producer_bill_with_bad_debt,
        					cv.amount_liability_difference_calc_vs_prev
        				) AS outstanding_balance,
        				cv.billing_instruction_id,
        				cv.instruction_confirmed_date,
        				cv.instruction_confirmed_by			
        			FROM #CalculatedValues AS cv;

            DROP TABLE #CalculatedValues;
        END'
    EXEC(@sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250725133129_AlterInsertInvoiceDetails'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250725133129_AlterInsertInvoiceDetails', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250728083102_UpdateBillingInstructionId'
)
BEGIN
    IF OBJECT_ID(N'[dbo].[InsertInvoiceDetailsAtProducerLevel]', 'P') IS NOT NULL  
    DROP PROCEDURE [dbo].[InsertInvoiceDetailsAtProducerLevel];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250728083102_UpdateBillingInstructionId'
)
BEGIN
    DECLARE @sql NVARCHAR(MAX) 
    SET @sql = N'CREATE PROCEDURE [dbo].[InsertInvoiceDetailsAtProducerLevel]
        (
            @instructionConfirmedBy NVARCHAR(4000),
            @instructionConfirmedDate DATETIME2(7),
            @calculatorRunID INT
        )
        AS
        BEGIN
            SET NOCOUNT OFF
            -- Temp table to hold calculated values
            CREATE TABLE #CalculatedValues (
                calculator_run_id INT,
                producer_id INT,
                total_producer_bill_with_bad_debt DECIMAL(18,2),
                current_year_invoice_total_to_date DECIMAL(18,2),
                amount_liability_difference_calc_vs_prev DECIMAL(18,2),
                suggested_billing_instruction NVARCHAR(4000),
                billing_instruction_accept_reject NVARCHAR(4000),
                invoice_amount DECIMAL(18,2),
                instruction_confirmed_by NVARCHAR(4000),
                instruction_confirmed_date DATETIME2(7),
                billing_instruction_id NVARCHAR(4000)
            );

            -- Insert into temp table
            INSERT INTO #CalculatedValues
            SELECT 
                prsbi.calculator_run_id,
                prsbi.producer_id,
                prsbi.total_producer_bill_with_bad_debt, 
                prsbi.current_year_invoice_total_to_date,
                prsbi.amount_liability_difference_calc_vs_prev,
                prsbi.suggested_billing_instruction,
                prsbi.billing_instruction_accept_reject,
                dbo.GetInvoiceAmount(
                    prsbi.billing_instruction_accept_reject,
                    prsbi.suggested_billing_instruction,
                    prsbi.total_producer_bill_with_bad_debt,
                    prsbi.amount_liability_difference_calc_vs_prev
                ) AS invoice_amount,
                @instructionConfirmedBy AS instruction_confirmed_by,
                @instructionConfirmedDate AS instruction_confirmed_date,
                CONCAT(prsbi.calculator_run_id, ''_'', prsbi.producer_id) AS billing_instruction_id
            FROM dbo.producer_resultfile_suggested_billing_instruction AS prsbi
            WHERE prsbi.calculator_run_id = @calculatorRunID

            -- First SELECT using the temp table
        	INSERT INTO [dbo].[producer_designated_run_invoice_instruction] (
        		producer_id,
        		calculator_run_id,
        		current_year_invoiced_total_after_this_run,
        		invoice_amount,
        		outstanding_balance,
        		billing_instruction_id,
        		instruction_confirmed_date,
        		instruction_confirmed_by
        		)
        			SELECT 
        				cv.producer_id,
        				cv.calculator_run_id,
        				dbo.GetCurrentYearInvoicedTotalAfterThisRun(
        					cv.billing_instruction_accept_reject,
        					cv.suggested_billing_instruction,
        					cv.current_year_invoice_total_to_date,
        					cv.invoice_amount
        				) AS current_year_invoiced_total_after_this_run,
        				cv.invoice_amount,
        				dbo.GetOutstandingBalance(
        					cv.billing_instruction_accept_reject,
        					cv.suggested_billing_instruction,
        					cv.total_producer_bill_with_bad_debt,
        					cv.amount_liability_difference_calc_vs_prev
        				) AS outstanding_balance,
        				cv.billing_instruction_id,
        				cv.instruction_confirmed_date,
        				cv.instruction_confirmed_by			
        			FROM #CalculatedValues AS cv;

            DROP TABLE #CalculatedValues;
        END'
    EXEC(@sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250728083102_UpdateBillingInstructionId'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250728083102_UpdateBillingInstructionId', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250814125052_AlterCreateRunPomProcedure'
)
BEGIN
    IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND OBJECT_ID = OBJECT_ID('[dbo].[CreateRunPom]'))
    DROP PROCEDURE [dbo].[CreateRunPom];
    declare @Sql varchar(max)
    SET @Sql = N'CREATE PROCEDURE [dbo].[CreateRunPom]
    (
        -- Add the parameters for the stored procedure here
        @RunId int,
    	@calendarYear varchar(400),
    	@createdBy varchar(400)
    )
    AS
    BEGIN
        -- SET NOCOUNT ON added to prevent extra result sets from
        -- interfering with SELECT statements.
        SET NOCOUNT ON

    	declare @DateNow datetime, @pomDataMasterid int
    	SET @DateNow = GETDATE()

    	declare @oldCalcRunPomMasterId int
        SET @oldCalcRunPomMasterId = (select top 1 id from dbo.calculator_run_pom_data_master order by id desc)
    	Update calculator_run_pom_data_master SET effective_to = @DateNow WHERE id = @oldCalcRunPomMasterId

    	INSERT into dbo.calculator_run_pom_data_master
    	(calendar_year, created_at, created_by, effective_from, effective_to)
    	values
    	(@calendarYear, @DateNow, @createdBy, @DateNow, NULL)

    	SET @pomDataMasterid  = CAST(scope_identity() AS int);

    	INSERT into 
    		dbo.calculator_run_pom_data_detail
    		(calculator_run_pom_data_master_id, 
    			load_ts,
    			organisation_id,
    			packaging_activity,
    			packaging_type,
    			packaging_class,
    			packaging_material,
    			packaging_material_weight,
    			submission_period,
    			submission_period_desc,
    			subsidiary_id)
    	SELECT  @pomDataMasterid,
    			load_ts,
    			organisation_id,
    			packaging_activity,
    			packaging_type,
    			packaging_class,
    			packaging_material,
    			packaging_material_weight,
    			submission_period,
    			submission_period_desc,
    			CASE			
    			WHEN LTRIM(RTRIM(subsidiary_id)) = ''''
    			THEN NULL
    			ELSE subsidiary_id
    			END			
    			as subsidiary_id
    			from 
    			dbo.pom_data

    	 Update dbo.calculator_run Set calculator_run_pom_data_master_id = @pomDataMasterid where id = @RunId

    END'
    EXEC(@Sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250814125052_AlterCreateRunPomProcedure'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250814125052_AlterCreateRunPomProcedure', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250814130248_AlterCreateRunOrganisationProcedure'
)
BEGIN
    IF EXISTS (SELECT * FROM sys.objects WHERE type = 'P' AND OBJECT_ID = OBJECT_ID('[dbo].[CreateRunOrganization]'))
     DROP PROCEDURE[dbo].[CreateRunOrganization];
    declare @Sql varchar(max)
    SET @Sql = N'CREATE PROCEDURE [dbo].[CreateRunOrganization]
                    (
                        @RunId int,
                        @calendarYear varchar(400),
                        @createdBy varchar(400)
                    )
                    AS
                    BEGIN
                        SET NOCOUNT ON

                        declare @DateNow datetime, @orgDataMasterid int
                        SET @DateNow = GETDATE()

                        declare @oldCalcRunOrgMasterId int
                        SET @oldCalcRunOrgMasterId = (select top 1 id from dbo.calculator_run_organization_data_master order by id desc)

                        Update calculator_run_organization_data_master SET effective_to = @DateNow WHERE id = @oldCalcRunOrgMasterId

                        INSERT into dbo.calculator_run_organization_data_master
                        (calendar_year, created_at, created_by, effective_from, effective_to)
                        values
                        (@calendarYear, @DateNow, @createdBy, @DateNow, NULL)

                        SET @orgDataMasterid  = CAST(scope_identity() AS int);

                        INSERT 
                        into 
                            dbo.calculator_run_organization_data_detail
                            (calculator_run_organization_data_master_id, 
                                load_ts,
                                organisation_id,
                                organisation_name,
                                trading_name,
                                submission_period_desc,
                                subsidiary_id)
                        SELECT  @orgDataMasterid, 
                                load_ts,
                                organisation_id,
                                organisation_name,
                                trading_name,
                                submission_period_desc,
                                CASE			
    							WHEN LTRIM(RTRIM(subsidiary_id)) = ''''
    							THEN NULL
    							ELSE subsidiary_id
    							END			
    							as subsidiary_id 
                                from 
                                dbo.organisation_data

                        Update dbo.calculator_run Set calculator_run_organization_data_master_id = @orgDataMasterid where id = @RunId

                    END'
    EXEC(@Sql) 
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250814130248_AlterCreateRunOrganisationProcedure'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250814130248_AlterCreateRunOrganisationProcedure', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250815134048_AddProducerIdIndex'
)
BEGIN
    CREATE INDEX [IX_producer_resultfile_suggested_billing_instruction_producer_id] ON [producer_resultfile_suggested_billing_instruction] ([producer_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250815134048_AddProducerIdIndex'
)
BEGIN
    CREATE INDEX [IX_producer_detail_producer_id] ON [producer_detail] ([producer_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250815134048_AddProducerIdIndex'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250815134048_AddProducerIdIndex', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250909091510_UpdateProducerSuggestedBilling'
)
BEGIN
    DECLARE @var31 nvarchar(max);
    SELECT @var31 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[producer_resultfile_suggested_billing_instruction]') AND [c].[name] = N'total_producer_bill_with_bad_debt');
    IF @var31 IS NOT NULL EXEC(N'ALTER TABLE [producer_resultfile_suggested_billing_instruction] DROP CONSTRAINT ' + @var31 + ';');
    ALTER TABLE [producer_resultfile_suggested_billing_instruction] ALTER COLUMN [total_producer_bill_with_bad_debt] decimal(18,2) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250909091510_UpdateProducerSuggestedBilling'
)
BEGIN
    DECLARE @var32 nvarchar(max);
    SELECT @var32 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[producer_resultfile_suggested_billing_instruction]') AND [c].[name] = N'suggested_invoice_amount');
    IF @var32 IS NOT NULL EXEC(N'ALTER TABLE [producer_resultfile_suggested_billing_instruction] DROP CONSTRAINT ' + @var32 + ';');
    ALTER TABLE [producer_resultfile_suggested_billing_instruction] ALTER COLUMN [suggested_invoice_amount] decimal(18,2) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250909091510_UpdateProducerSuggestedBilling'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250909091510_UpdateProducerSuggestedBilling', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20250911160340_CorrectMigration'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20250911160340_CorrectMigration', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251003125307_AlterGetCurrentYearInvoicedTotalAfterThisRunFunction'
)
BEGIN
    IF OBJECT_ID(N'[dbo].[GetCurrentYearInvoicedTotalAfterThisRun]', 'FN') IS NOT NULL  
    DROP FUNCTION [dbo].GetCurrentYearInvoicedTotalAfterThisRun
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251003125307_AlterGetCurrentYearInvoicedTotalAfterThisRunFunction'
)
BEGIN
    DECLARE @sql NVARCHAR(MAX) 
    SET @sql = N'CREATE FUNCTION [dbo].[GetCurrentYearInvoicedTotalAfterThisRun] ( 
        @billingInstructionAcceptReject      VARCHAR(250),
        @suggestedBillingInstruction         VARCHAR(250),
        @currentYearInvoicedTotalToDate      DECIMAL(18,2),
        @invoiceAmount                       DECIMAL(18,2)
    )
    RETURNS DECIMAL(18,2)
    AS
    BEGIN
        -- Rule 1: Cancelled and Rejected instruction always returns last invoiced values
        IF @suggestedBillingInstruction = ''CANCEL'' AND @billingInstructionAcceptReject = ''Rejected''
             RETURN ISNULL(@currentYearInvoicedTotalToDate, 0);

        -- Rule 2: Cancelled instruction always returns NULL
        IF @suggestedBillingInstruction = ''CANCEL'' AND @billingInstructionAcceptReject = ''Accepted''
            RETURN NULL;

        -- Rule 3: Rejected INITIAL returns NULL
        IF @billingInstructionAcceptReject = ''Rejected'' AND @suggestedBillingInstruction = ''INITIAL''
            RETURN NULL;

        -- Rule 4: Rejected (but not INITIAL) returns current total as-is
        IF @billingInstructionAcceptReject = ''Rejected''
            RETURN ISNULL(@currentYearInvoicedTotalToDate, 0);

        -- Rule 5: Accepted or any other case adds invoice amount
        RETURN ISNULL(@currentYearInvoicedTotalToDate, 0) + ISNULL(@invoiceAmount, 0);
    END'
    EXEC(@sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251003125307_AlterGetCurrentYearInvoicedTotalAfterThisRunFunction'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251003125307_AlterGetCurrentYearInvoicedTotalAfterThisRunFunction', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023100303_AddErrorTables'
)
BEGIN
    CREATE TABLE [error_type] (
        [id] int NOT NULL IDENTITY,
        [name] nvarchar(250) NOT NULL,
        [description] nvarchar(max) NULL,
        CONSTRAINT [PK_error_type] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023100303_AddErrorTables'
)
BEGIN
    CREATE TABLE [error_report] (
        [id] int NOT NULL IDENTITY,
        [producer_id] int NOT NULL,
        [subsidiary_id] nvarchar(400) NULL,
        [calculator_run_id] int NOT NULL,
        [leaver_code] nvarchar(max) NULL,
        [error_type_id] int NOT NULL,
        [created_at] datetime2 NOT NULL,
        [created_by] nvarchar(400) NOT NULL,
        CONSTRAINT [PK_error_report] PRIMARY KEY ([id]),
        CONSTRAINT [FK_error_report_calculator_run_calculator_run_id] FOREIGN KEY ([calculator_run_id]) REFERENCES [calculator_run] ([id]) ON DELETE CASCADE,
        CONSTRAINT [FK_error_report_error_type_error_type_id] FOREIGN KEY ([error_type_id]) REFERENCES [error_type] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023100303_AddErrorTables'
)
BEGIN
    CREATE INDEX [IX_error_report_calculator_run_id] ON [error_report] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023100303_AddErrorTables'
)
BEGIN
    CREATE INDEX [IX_error_report_error_type_id] ON [error_report] ([error_type_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023100303_AddErrorTables'
)
BEGIN
    CREATE UNIQUE INDEX [IX_error_type_name] ON [error_type] ([name]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023100303_AddErrorTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251023100303_AddErrorTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023123530_AddNonClusteredIndexes'
)
BEGIN
    DROP INDEX [IX_producer_designated_run_invoice_instruction_calculator_run_id] ON [producer_designated_run_invoice_instruction];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023123530_AddNonClusteredIndexes'
)
BEGIN
    DROP INDEX [IX_calculator_run_calculator_run_classification_id] ON [calculator_run];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023123530_AddNonClusteredIndexes'
)
BEGIN
    CREATE NONCLUSTERED INDEX [IX_index_producer_invoiced_material_net_tonnage] ON [producer_invoiced_material_net_tonnage] ([producer_id], [calculator_run_id], [id]) INCLUDE ([material_id], [invoiced_net_tonnage]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023123530_AddNonClusteredIndexes'
)
BEGIN
    CREATE NONCLUSTERED INDEX [IX_index_producer_designated_run_invoice] ON [producer_designated_run_invoice_instruction] ([calculator_run_id], [producer_id], [id]) INCLUDE ([current_year_invoiced_total_after_this_run], [invoice_amount], [outstanding_balance], [billing_instruction_id], [instruction_confirmed_date], [instruction_confirmed_by]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023123530_AddNonClusteredIndexes'
)
BEGIN
    CREATE NONCLUSTERED INDEX [IX_index_calculator_run] ON [calculator_run] ([calculator_run_classification_id], [financial_year], [is_billing_file_generating], [id]) INCLUDE ([name], [created_by], [created_at], [updated_by], [updated_at], [calculator_run_organization_data_master_id], [calculator_run_pom_data_master_id], [default_parameter_setting_master_id], [lapcap_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251023123530_AddNonClusteredIndexes'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251023123530_AddNonClusteredIndexes', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251024094126_AddErrorTypesReferenceData'
)
BEGIN
    DROP INDEX [IX_error_type_name] ON [error_type];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251024094126_AddErrorTypesReferenceData'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'description', N'name') AND [object_id] = OBJECT_ID(N'[error_type]'))
        SET IDENTITY_INSERT [error_type] ON;
    EXEC(N'INSERT INTO [error_type] ([id], [description], [name])
    VALUES (1, N''Where there is a misalignment between the POM files structure and the Registration file structure re Producer IDs and Subsidiary IDs'', N''Missing Registration Data''),
    (2, N''Where there is more than one entry for a producer that has an obligated leaver code.'', N''Conflicting Obligations (Leaver Codes)''),
    (3, N''Where there is more than one entry for a producer that has a blank leaver code and where there are no obligated leaver code entries'', N''Conflicting Obligations (Blank)''),
    (4, N''Where a producer is flagged with a leaver code of 11 (Insolvent) or 12 (No longer performing a producer function)'', N''No longer trading''),
    (5, N''Where a producer only appears with Not Obligated leaver codes.'', N''Not Obligated''),
    (6, N''Where the producer is only flagged as a leaver of a compliance scheme (Leaver Code 13 and 14)'', N''Compliance Scheme Leaver''),
    (7, N''Where a producer leaves a compliance scheme and is obligated as a direct producer.'', N''Compliance Scheme to Direct Producer''),
    (8, N''Where a producer has an entry for a non-valid leaver code.'', N''Invalid Leaver Code''),
    (9, N''Catch all for other errors'', N''Unknown error'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'description', N'name') AND [object_id] = OBJECT_ID(N'[error_type]'))
        SET IDENTITY_INSERT [error_type] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251024094126_AddErrorTypesReferenceData'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251024094126_AddErrorTypesReferenceData', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251029132348_UpdateErrorTypesSeedDataReplaceUnknownType'
)
BEGIN
    EXEC(N'UPDATE [error_type] SET [description] = N''Where a leaver or joiner date falls outside of the calendar year boundary.'', [name] = N''Date input issue''
    WHERE [id] = 9;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251029132348_UpdateErrorTypesSeedDataReplaceUnknownType'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'description', N'name') AND [object_id] = OBJECT_ID(N'[error_type]'))
        SET IDENTITY_INSERT [error_type] ON;
    EXEC(N'INSERT INTO [error_type] ([id], [description], [name])
    VALUES (10, N''Where a Organisation (Producer or Subsidiary) ID does not conform to the 6 digit structure.'', N''Invalid Organisation ID'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'description', N'name') AND [object_id] = OBJECT_ID(N'[error_type]'))
        SET IDENTITY_INSERT [error_type] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251029132348_UpdateErrorTypesSeedDataReplaceUnknownType'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251029132348_UpdateErrorTypesSeedDataReplaceUnknownType', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251031131142_RemoveErrorTypeDescriptionColumnAndSeedData'
)
BEGIN
    DECLARE @var33 nvarchar(max);
    SELECT @var33 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[error_type]') AND [c].[name] = N'description');
    IF @var33 IS NOT NULL EXEC(N'ALTER TABLE [error_type] DROP CONSTRAINT ' + @var33 + ';');
    ALTER TABLE [error_type] DROP COLUMN [description];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251031131142_RemoveErrorTypeDescriptionColumnAndSeedData'
)
BEGIN
    CREATE UNIQUE INDEX [IX_error_type_name] ON [error_type] ([name]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251031131142_RemoveErrorTypeDescriptionColumnAndSeedData'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251031131142_RemoveErrorTypeDescriptionColumnAndSeedData', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251117125358_AddSubmitterIdObligationStatusInPOMandOrg'
)
BEGIN
    ALTER TABLE [pom_data] ADD [submitter_id] uniqueidentifier NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251117125358_AddSubmitterIdObligationStatusInPOMandOrg'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [obligation_status] nvarchar(max) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251117125358_AddSubmitterIdObligationStatusInPOMandOrg'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [submitter_id] uniqueidentifier NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251117125358_AddSubmitterIdObligationStatusInPOMandOrg'
)
BEGIN
    ALTER TABLE [calculator_run_pom_data_detail] ADD [submitter_id] uniqueidentifier NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251117125358_AddSubmitterIdObligationStatusInPOMandOrg'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [obligation_status] nvarchar(max) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251117125358_AddSubmitterIdObligationStatusInPOMandOrg'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [submitter_id] uniqueidentifier NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251117125358_AddSubmitterIdObligationStatusInPOMandOrg'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251117125358_AddSubmitterIdObligationStatusInPOMandOrg', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251117130042_ModifyCreateRunOrgAndCreateRunPOMSprocs'
)
BEGIN
    IF EXISTS (SELECT 1 FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[CreateRunOrganization]') AND type = N'P')
        DROP PROCEDURE [dbo].[CreateRunOrganization];
    EXEC(N'CREATE PROCEDURE [dbo].[CreateRunOrganization]
    (
        @RunId int,
        @calendarYear varchar(400),
        @createdBy varchar(400)
    )
    AS
    BEGIN
        SET NOCOUNT ON

        declare @DateNow datetime, @orgDataMasterid int
        SET @DateNow = GETDATE()

        declare @oldCalcRunOrgMasterId int
        SET @oldCalcRunOrgMasterId = (select top 1 id from dbo.calculator_run_organization_data_master order by id desc)
        Update calculator_run_organization_data_master SET effective_to = @DateNow WHERE id = @oldCalcRunOrgMasterId

        INSERT into dbo.calculator_run_organization_data_master
            (calendar_year, created_at, created_by, effective_from, effective_to)
        values
            (@calendarYear, @DateNow, @createdBy, @DateNow, NULL)

        SET @orgDataMasterid = CAST(scope_identity() AS int);

        INSERT into dbo.calculator_run_organization_data_detail
            (calculator_run_organization_data_master_id,
            load_ts,
            organisation_id,
            organisation_name,
            trading_name,
            submission_period_desc,
            subsidiary_id,
            obligation_status,
            submitter_id)
        SELECT @orgDataMasterid,
            load_ts,
            organisation_id,
            organisation_name,
            trading_name,
            submission_period_desc,
            CASE WHEN LTRIM(RTRIM(subsidiary_id)) = '''' THEN NULL ELSE subsidiary_id END as subsidiary_id,
            obligation_status,
            submitter_id
        from dbo.organisation_data

        Update dbo.calculator_run Set calculator_run_organization_data_master_id = @orgDataMasterid where id = @RunId
    END')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251117130042_ModifyCreateRunOrgAndCreateRunPOMSprocs'
)
BEGIN
    IF EXISTS (SELECT 1 FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[CreateRunPom]') AND type = N'P')
        DROP PROCEDURE [dbo].[CreateRunPom];
    EXEC(N'CREATE PROCEDURE [dbo].[CreateRunPom]
    (
        -- Add the parameters for the stored procedure here
        @RunId int,
        @calendarYear varchar(400),
        @createdBy varchar(400)
    )
    AS
    BEGIN
        -- SET NOCOUNT ON added to prevent extra result sets from
        -- interfering with SELECT statements.
        SET NOCOUNT ON

        declare @DateNow datetime, @pomDataMasterid int
        SET @DateNow = GETDATE()

        declare @oldCalcRunPomMasterId int
        SET @oldCalcRunPomMasterId = (select top 1 id from dbo.calculator_run_pom_data_master order by id desc)
        Update calculator_run_pom_data_master SET effective_to = @DateNow WHERE id = @oldCalcRunPomMasterId

        INSERT into dbo.calculator_run_pom_data_master
            (calendar_year, created_at, created_by, effective_from, effective_to)
        values
            (@calendarYear, @DateNow, @createdBy, @DateNow, NULL)

        SET @pomDataMasterid = CAST(scope_identity() AS int);

        INSERT into dbo.calculator_run_pom_data_detail
            (calculator_run_pom_data_master_id,
            load_ts,
            organisation_id,
            packaging_activity,
            packaging_type,
            packaging_class,
            packaging_material,
            packaging_material_weight,
            submission_period,
            submission_period_desc,
            subsidiary_id,
            submitter_id)
        SELECT @pomDataMasterid,
            load_ts,
            organisation_id,
            packaging_activity,
            packaging_type,
            packaging_class,
            packaging_material,
            packaging_material_weight,
            submission_period,
            submission_period_desc,
            CASE WHEN LTRIM(RTRIM(subsidiary_id)) = '''' THEN NULL ELSE subsidiary_id END as subsidiary_id,
            submitter_id
        from dbo.pom_data

        Update dbo.calculator_run Set calculator_run_pom_data_master_id = @pomDataMasterid where id = @RunId
    END')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251117130042_ModifyCreateRunOrgAndCreateRunPOMSprocs'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251117130042_ModifyCreateRunOrgAndCreateRunPOMSprocs', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    UPDATE organisation_data SET organisation_id = 0 WHERE organisation_id IS NULL
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    UPDATE calculator_run_pom_data_detail SET organisation_id = 0 WHERE organisation_id IS NULL
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    DECLARE @var34 nvarchar(max);
    SELECT @var34 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[organisation_data]') AND [c].[name] = N'submission_period_desc');
    IF @var34 IS NOT NULL EXEC(N'ALTER TABLE [organisation_data] DROP CONSTRAINT ' + @var34 + ';');
    ALTER TABLE [organisation_data] DROP COLUMN [submission_period_desc];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    EXEC sp_rename N'[calculator_run_organization_data_detail].[submission_period_desc]', N'status_code', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    DECLARE @var35 nvarchar(max);
    SELECT @var35 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[organisation_data]') AND [c].[name] = N'organisation_id');
    IF @var35 IS NOT NULL EXEC(N'ALTER TABLE [organisation_data] DROP CONSTRAINT ' + @var35 + ';');
    ALTER TABLE [organisation_data] ALTER COLUMN [organisation_id] int NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    DECLARE @var36 nvarchar(max);
    SELECT @var36 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[organisation_data]') AND [c].[name] = N'obligation_status');
    IF @var36 IS NOT NULL EXEC(N'ALTER TABLE [organisation_data] DROP CONSTRAINT ' + @var36 + ';');
    ALTER TABLE [organisation_data] ALTER COLUMN [obligation_status] nvarchar(10) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [error_code] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [num_days_obligated] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [status_code] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    DECLARE @var37 nvarchar(max);
    SELECT @var37 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_organization_data_detail]') AND [c].[name] = N'organisation_id');
    IF @var37 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_organization_data_detail] DROP CONSTRAINT ' + @var37 + ';');
    ALTER TABLE [calculator_run_organization_data_detail] ALTER COLUMN [organisation_id] int NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    DECLARE @var38 nvarchar(max);
    SELECT @var38 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_organization_data_detail]') AND [c].[name] = N'obligation_status');
    IF @var38 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_organization_data_detail] DROP CONSTRAINT ' + @var38 + ';');
    ALTER TABLE [calculator_run_organization_data_detail] ALTER COLUMN [obligation_status] nvarchar(10) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [error_code] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [num_days_obligated] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'name') AND [object_id] = OBJECT_ID(N'[error_type]'))
        SET IDENTITY_INSERT [error_type] ON;
    EXEC(N'INSERT INTO [error_type] ([id], [name])
    VALUES (11, N''Missing POM data'')');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'id', N'name') AND [object_id] = OBJECT_ID(N'[error_type]'))
        SET IDENTITY_INSERT [error_type] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    IF EXISTS (SELECT 1 FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[CreateRunOrganization]') AND type = N'P')
    				DROP PROCEDURE [dbo].[CreateRunOrganization];
                    declare @Sql varchar(max);
    				SET @Sql = N'CREATE PROCEDURE [dbo].[CreateRunOrganization]                
    				(                    @RunId int,                    @calendarYear varchar(400),                    @createdBy varchar(400)                )                
    				AS                
    				BEGIN                    
    				SET NOCOUNT ON                    
    					declare @DateNow datetime, @orgDataMasterid int                    
    						SET @DateNow = GETDATE()                    
    					declare @oldCalcRunOrgMasterId int                    
    						SET @oldCalcRunOrgMasterId = (select top 1 id from dbo.calculator_run_organization_data_master order by id desc)                    
    					Update calculator_run_organization_data_master SET effective_to = @DateNow 
    						WHERE id = @oldCalcRunOrgMasterId                    
    					INSERT into dbo.calculator_run_organization_data_master                    
    						(calendar_year, created_at, created_by, effective_from, effective_to)                    
    					values                    
    						(@calendarYear, @DateNow, @createdBy, @DateNow, NULL)                    
    					SET @orgDataMasterid  = CAST(scope_identity() AS int);                    
    					INSERT  into dbo.calculator_run_organization_data_detail                        
    						(calculator_run_organization_data_master_id,
    						load_ts,organisation_id,
    						organisation_name,
    						trading_name,                            
    						subsidiary_id,
    						obligation_status,
    						submitter_id,
                            status_code,
                            num_days_obligated,
                            error_code)                    
    					SELECT  @orgDataMasterid,                             
    					load_ts,                            
    					organisation_id,                            
    					organisation_name,                            
    					trading_name,                            
    					CASE WHEN LTRIM(RTRIM(subsidiary_id)) = '''' THEN NULL ELSE subsidiary_id END as subsidiary_id,
    					obligation_status,
    					submitter_id,
                        status_code,
                        num_days_obligated,
                        error_code
    					from                             
    						dbo.organisation_data                    
    					Update dbo.calculator_run Set calculator_run_organization_data_master_id = @orgDataMasterid where id = @RunId                
    					END'
    				EXEC(@Sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    GRANT EXEC ON [dbo].[InsertInvoiceDetailsAtProducerLevel] TO PUBLIC;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    GRANT EXEC ON [dbo].[CreateRunPom] TO PUBLIC;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    GRANT EXEC ON [dbo].[CreateRunOrganization] TO PUBLIC;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251204164331_AddColumnsToOrgDetailAndModifySproc'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251204164331_AddColumnsToOrgDetailAndModifySproc', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251209101514_GrantPermissions'
)
BEGIN
    GRANT EXEC ON [dbo].[InsertInvoiceDetailsAtProducerLevel] TO PUBLIC;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251209101514_GrantPermissions'
)
BEGIN
    GRANT EXEC ON [dbo].[CreateRunPom] TO PUBLIC;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251209101514_GrantPermissions'
)
BEGIN
    GRANT EXEC ON [dbo].[CreateRunOrganization] TO PUBLIC;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251209101514_GrantPermissions'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251209101514_GrantPermissions', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251209164843_AmendErrorReport'
)
BEGIN
    ALTER TABLE [error_report] DROP CONSTRAINT [FK_error_report_error_type_error_type_id];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251209164843_AmendErrorReport'
)
BEGIN
    DROP TABLE [error_type];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251209164843_AmendErrorReport'
)
BEGIN
    DROP INDEX [IX_error_report_error_type_id] ON [error_report];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251209164843_AmendErrorReport'
)
BEGIN
    DECLARE @var39 nvarchar(max);
    SELECT @var39 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[error_report]') AND [c].[name] = N'error_type_id');
    IF @var39 IS NOT NULL EXEC(N'ALTER TABLE [error_report] DROP CONSTRAINT ' + @var39 + ';');
    ALTER TABLE [error_report] DROP COLUMN [error_type_id];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251209164843_AmendErrorReport'
)
BEGIN
    ALTER TABLE [error_report] ADD [error_code] nvarchar(100) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251209164843_AmendErrorReport'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251209164843_AmendErrorReport', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251217120330_JoinerLeaverDatesOrg'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [joiner_date] nvarchar(50) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251217120330_JoinerLeaverDatesOrg'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [leaver_date] nvarchar(50) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251217120330_JoinerLeaverDatesOrg'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [joiner_date] nvarchar(50) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251217120330_JoinerLeaverDatesOrg'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [leaver_date] nvarchar(50) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251217120330_JoinerLeaverDatesOrg'
)
BEGIN
    IF EXISTS (SELECT 1 FROM sys.objects WHERE object_id = OBJECT_ID(N'[dbo].[CreateRunOrganization]') AND type = N'P')
                    DROP PROCEDURE [dbo].[CreateRunOrganization];
                    declare @Sql varchar(max);
                    SET @Sql = N'CREATE PROCEDURE [dbo].[CreateRunOrganization]                
                    (                    @RunId int,                    @calendarYear varchar(400),                    @createdBy varchar(400)                )                
                    AS                
                    BEGIN                    
                    SET NOCOUNT ON                    
                        declare @DateNow datetime, @orgDataMasterid int                    
                            SET @DateNow = GETDATE()                    
                        declare @oldCalcRunOrgMasterId int                    
                            SET @oldCalcRunOrgMasterId = (select top 1 id from dbo.calculator_run_organization_data_master order by id desc)                    
                        Update calculator_run_organization_data_master SET effective_to = @DateNow 
                            WHERE id = @oldCalcRunOrgMasterId                    
                        INSERT into dbo.calculator_run_organization_data_master                    
                            (calendar_year, created_at, created_by, effective_from, effective_to)                    
                        values                    
                            (@calendarYear, @DateNow, @createdBy, @DateNow, NULL)                    
                        SET @orgDataMasterid  = CAST(scope_identity() AS int);                    
                        INSERT  into dbo.calculator_run_organization_data_detail                        
                            (calculator_run_organization_data_master_id,
                            load_ts,organisation_id,
                            organisation_name,
                            trading_name,                            
                            subsidiary_id,
                            obligation_status,
                            submitter_id,
                            status_code,
                            num_days_obligated,
                            error_code,
                            joiner_date,
                            leaver_date)                    
                        SELECT  @orgDataMasterid,                             
                        load_ts,                            
                        organisation_id,                            
                        organisation_name,                            
                        trading_name,                            
                        CASE WHEN LTRIM(RTRIM(subsidiary_id)) = '''' THEN NULL ELSE subsidiary_id END as subsidiary_id,
                        obligation_status,
                        submitter_id,
                        status_code,
                        num_days_obligated,
                        error_code,
                        joiner_date,
                        leaver_date
                        from                             
                            dbo.organisation_data                    
                        Update dbo.calculator_run Set calculator_run_organization_data_master_id = @orgDataMasterid where id = @RunId                
                        END'
                    EXEC(@Sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251217120330_JoinerLeaverDatesOrg'
)
BEGIN
    GRANT EXEC ON [dbo].[CreateRunOrganization] TO PUBLIC;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20251217120330_JoinerLeaverDatesOrg'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20251217120330_JoinerLeaverDatesOrg', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260107144455_AddFutureSubmissionPeriods'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] ON;
    EXEC(N'INSERT INTO [submission_period_lookup] ([submission_period], [submission_period_desc], [start_date], [end_date], [days_in_submission_period], [days_in_whole_period], [scaleup_factor])
    VALUES (N''2025-H1'', N''January to June 2025'', ''2025-01-01T00:00:00.0000000+00:00'', ''2025-06-30T23:59:59.0000000+01:00'', 181, 181, 1.0),
    (N''2025-H2'', N''July to December 2025'', ''2025-07-01T00:00:00.0000000+01:00'', ''2025-12-31T23:59:59.0000000+00:00'', 184, 184, 1.0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260107144455_AddFutureSubmissionPeriods'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] ON;
    EXEC(N'INSERT INTO [submission_period_lookup] ([submission_period], [submission_period_desc], [start_date], [end_date], [days_in_submission_period], [days_in_whole_period], [scaleup_factor])
    VALUES (N''2026-H1'', N''January to June 2026'', ''2026-01-01T00:00:00.0000000+00:00'', ''2026-06-30T23:59:59.0000000+01:00'', 181, 181, 1.0),
    (N''2026-H2'', N''July to December 2026'', ''2026-07-01T00:00:00.0000000+01:00'', ''2026-12-31T23:59:59.0000000+00:00'', 184, 184, 1.0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260107144455_AddFutureSubmissionPeriods'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] ON;
    EXEC(N'INSERT INTO [submission_period_lookup] ([submission_period], [submission_period_desc], [start_date], [end_date], [days_in_submission_period], [days_in_whole_period], [scaleup_factor])
    VALUES (N''2027-H1'', N''January to June 2027'', ''2027-01-01T00:00:00.0000000+00:00'', ''2027-06-30T23:59:59.0000000+01:00'', 181, 181, 1.0),
    (N''2027-H2'', N''July to December 2027'', ''2027-07-01T00:00:00.0000000+01:00'', ''2027-12-31T23:59:59.0000000+00:00'', 184, 184, 1.0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260107144455_AddFutureSubmissionPeriods'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] ON;
    EXEC(N'INSERT INTO [submission_period_lookup] ([submission_period], [submission_period_desc], [start_date], [end_date], [days_in_submission_period], [days_in_whole_period], [scaleup_factor])
    VALUES (N''2028-H1'', N''January to June 2028'', ''2028-01-01T00:00:00.0000000+00:00'', ''2028-06-30T23:59:59.0000000+01:00'', 182, 182, 1.0),
    (N''2028-H2'', N''July to December 2028'', ''2028-07-01T00:00:00.0000000+01:00'', ''2028-12-31T23:59:59.0000000+00:00'', 184, 184, 1.0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260107144455_AddFutureSubmissionPeriods'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] ON;
    EXEC(N'INSERT INTO [submission_period_lookup] ([submission_period], [submission_period_desc], [start_date], [end_date], [days_in_submission_period], [days_in_whole_period], [scaleup_factor])
    VALUES (N''2029-H1'', N''January to June 2029'', ''2029-01-01T00:00:00.0000000+00:00'', ''2029-06-30T23:59:59.0000000+01:00'', 181, 181, 1.0),
    (N''2029-H2'', N''July to December 2029'', ''2029-07-01T00:00:00.0000000+01:00'', ''2029-12-31T23:59:59.0000000+00:00'', 184, 184, 1.0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260107144455_AddFutureSubmissionPeriods'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] ON;
    EXEC(N'INSERT INTO [submission_period_lookup] ([submission_period], [submission_period_desc], [start_date], [end_date], [days_in_submission_period], [days_in_whole_period], [scaleup_factor])
    VALUES (N''2030-H1'', N''January to June 2030'', ''2030-01-01T00:00:00.0000000+00:00'', ''2030-06-30T23:59:59.0000000+01:00'', 181, 181, 1.0),
    (N''2030-H2'', N''July to December 2030'', ''2030-07-01T00:00:00.0000000+01:00'', ''2030-12-31T23:59:59.0000000+00:00'', 184, 184, 1.0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'submission_period', N'submission_period_desc', N'start_date', N'end_date', N'days_in_submission_period', N'days_in_whole_period', N'scaleup_factor') AND [object_id] = OBJECT_ID(N'[submission_period_lookup]'))
        SET IDENTITY_INSERT [submission_period_lookup] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260107144455_AddFutureSubmissionPeriods'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260107144455_AddFutureSubmissionPeriods', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260218155412_UpdateGetCurrentYearInvoicedTotalAfterThisRun'
)
BEGIN

                    IF OBJECT_ID(N'[dbo].[GetCurrentYearInvoicedTotalAfterThisRun]', 'FN') IS NOT NULL
                        DROP FUNCTION [dbo].GetCurrentYearInvoicedTotalAfterThisRun
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260218155412_UpdateGetCurrentYearInvoicedTotalAfterThisRun'
)
BEGIN
                    DECLARE @sql NVARCHAR(MAX)
                    SET @sql = N'CREATE FUNCTION [dbo].[GetCurrentYearInvoicedTotalAfterThisRun] (
                        @billingInstructionAcceptReject      VARCHAR(250),
                        @suggestedBillingInstruction         VARCHAR(250),
                        @currentYearInvoicedTotalToDate      DECIMAL(18,2),
                        @invoiceAmount                       DECIMAL(18,2)
                    )
                    RETURNS DECIMAL(18,2)
                    AS
                    BEGIN
                        -- Rule 1: Cancelled and Rejected instruction always returns last invoiced values
                        IF @suggestedBillingInstruction = ''CANCEL'' AND @billingInstructionAcceptReject = ''Rejected''
                             RETURN ISNULL(@currentYearInvoicedTotalToDate, 0);

                        -- Rule 2: Cancelled instruction always returns NULL
                        IF @suggestedBillingInstruction = ''CANCEL'' AND @billingInstructionAcceptReject = ''Accepted''
                            RETURN NULL;

                        -- Rule 3: Rejected INITIAL returns NULL
                        IF @billingInstructionAcceptReject = ''Rejected'' AND @suggestedBillingInstruction = ''INITIAL''
                            RETURN NULL;

                        -- Rule 4: Rejected (but not INITIAL) returns current total as-is
                        IF @billingInstructionAcceptReject = ''Rejected''
                            RETURN ISNULL(@currentYearInvoicedTotalToDate, 0);

                        -- Rule 5: Rebill replaces total with invoice amount
                        IF @suggestedBillingInstruction = ''REBILL''
                            RETURN ISNULL(@invoiceAmount, 0);

                        -- Rule 6: Accepted or any other case adds invoice amount
                        RETURN ISNULL(@currentYearInvoicedTotalToDate, 0) + ISNULL(@invoiceAmount, 0);
                    END'
                    EXEC(@sql)
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260218155412_UpdateGetCurrentYearInvoicedTotalAfterThisRun'
)
BEGIN
    GRANT EXEC ON [dbo].[GetCurrentYearInvoicedTotalAfterThisRun] TO PUBLIC;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260218155412_UpdateGetCurrentYearInvoicedTotalAfterThisRun'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260218155412_UpdateGetCurrentYearInvoicedTotalAfterThisRun', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260220163836_RemoveStoredProcsAndFuncs'
)
BEGIN
    DROP PROCEDURE IF EXISTS dbo.CreateRunOrganization
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260220163836_RemoveStoredProcsAndFuncs'
)
BEGIN
    DROP PROCEDURE IF EXISTS dbo.CreateRunPom
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260220163836_RemoveStoredProcsAndFuncs'
)
BEGIN
    DROP PROCEDURE IF EXISTS dbo.InsertInvoiceDetailsAtProducerLevel
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260220163836_RemoveStoredProcsAndFuncs'
)
BEGIN
    DROP FUNCTION IF EXISTS dbo.GetCurrentYearInvoicedTotalAfterThisRun
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260220163836_RemoveStoredProcsAndFuncs'
)
BEGIN
    DROP FUNCTION IF EXISTS dbo.GetInvoiceAmount
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260220163836_RemoveStoredProcsAndFuncs'
)
BEGIN
    DROP FUNCTION IF EXISTS dbo.GetOutstandingBalance
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260220163836_RemoveStoredProcsAndFuncs'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260220163836_RemoveStoredProcsAndFuncs', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [calculator_run] DROP CONSTRAINT [FK_calculator_run_calculator_run_financial_years_financial_year];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [default_parameter_setting_master] DROP CONSTRAINT [FK_default_parameter_setting_master_calculator_run_financial_years_parameter_year];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [lapcap_data_master] DROP CONSTRAINT [FK_lapcap_data_master_calculator_run_financial_years_projection_year];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [calculator_run_financial_years] DROP CONSTRAINT [PK_calculator_run_financial_years];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    DROP INDEX [IX_lapcap_data_master_projection_year] ON [lapcap_data_master];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    DROP INDEX [IX_default_parameter_setting_master_parameter_year] ON [default_parameter_setting_master];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    DROP INDEX [IX_calculator_run_financial_year] ON [calculator_run];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    DROP INDEX [IX_index_calculator_run] ON [calculator_run];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    EXEC sp_rename N'[calculator_run_financial_years]', N'calculator_run_relative_years', 'OBJECT';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [lapcap_data_master] ADD [relative_year] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [default_parameter_setting_master] ADD [relative_year] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [calculator_run_pom_data_master] ADD [relative_year] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_master] ADD [relative_year] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [calculator_run_relative_years] ADD [relative_year] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [relative_year] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    EXEC(N'UPDATE lapcap_data_master                      SET relative_year = CAST(LEFT(projection_year, 4) AS INT)')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    EXEC(N'UPDATE default_parameter_setting_master        SET relative_year = CAST(LEFT(parameter_year, 4) AS INT)')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    EXEC(N'UPDATE calculator_run_pom_data_master          SET relative_year = COALESCE(TRY_CAST(LEFT(calendar_year, 4) AS INT) + 1, 2025)')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    EXEC(N'UPDATE calculator_run_organization_data_master SET relative_year = COALESCE(TRY_CAST(LEFT(calendar_year, 4) AS INT) + 1, 2025)')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    EXEC(N'UPDATE calculator_run_relative_years           SET relative_year = CAST(LEFT(financial_Year, 4) AS INT)')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    EXEC(N'UPDATE calculator_run                          SET relative_year = CAST(LEFT(financial_Year, 4) AS INT)')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    DECLARE @var40 nvarchar(max);
    SELECT @var40 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[lapcap_data_master]') AND [c].[name] = N'projection_year');
    IF @var40 IS NOT NULL EXEC(N'ALTER TABLE [lapcap_data_master] DROP CONSTRAINT ' + @var40 + ';');
    ALTER TABLE [lapcap_data_master] DROP COLUMN [projection_year];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    DECLARE @var41 nvarchar(max);
    SELECT @var41 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[default_parameter_setting_master]') AND [c].[name] = N'parameter_year');
    IF @var41 IS NOT NULL EXEC(N'ALTER TABLE [default_parameter_setting_master] DROP CONSTRAINT ' + @var41 + ';');
    ALTER TABLE [default_parameter_setting_master] DROP COLUMN [parameter_year];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    DECLARE @var42 nvarchar(max);
    SELECT @var42 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_pom_data_master]') AND [c].[name] = N'calendar_year');
    IF @var42 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_pom_data_master] DROP CONSTRAINT ' + @var42 + ';');
    ALTER TABLE [calculator_run_pom_data_master] DROP COLUMN [calendar_year];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    DECLARE @var43 nvarchar(max);
    SELECT @var43 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_organization_data_master]') AND [c].[name] = N'calendar_year');
    IF @var43 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_organization_data_master] DROP CONSTRAINT ' + @var43 + ';');
    ALTER TABLE [calculator_run_organization_data_master] DROP COLUMN [calendar_year];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    DECLARE @var44 nvarchar(max);
    SELECT @var44 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_relative_years]') AND [c].[name] = N'financial_Year');
    IF @var44 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_relative_years] DROP CONSTRAINT ' + @var44 + ';');
    ALTER TABLE [calculator_run_relative_years] DROP COLUMN [financial_Year];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    DECLARE @var45 nvarchar(max);
    SELECT @var45 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run]') AND [c].[name] = N'financial_year');
    IF @var45 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run] DROP CONSTRAINT ' + @var45 + ';');
    ALTER TABLE [calculator_run] DROP COLUMN [financial_year];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [calculator_run_relative_years] ADD CONSTRAINT [PK_calculator_run_relative_years] PRIMARY KEY ([relative_year]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    CREATE INDEX [IX_lapcap_data_master_relative_year] ON [lapcap_data_master] ([relative_year]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    CREATE INDEX [IX_default_parameter_setting_master_relative_year] ON [default_parameter_setting_master] ([relative_year]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    CREATE INDEX [IX_calculator_run_pom_data_master_relative_year] ON [calculator_run_pom_data_master] ([relative_year]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    CREATE INDEX [IX_calculator_run_organization_data_master_relative_year] ON [calculator_run_organization_data_master] ([relative_year]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    CREATE INDEX [IX_calculator_run_relative_year] ON [calculator_run] ([relative_year]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    CREATE NONCLUSTERED INDEX [IX_index_calculator_run] ON [calculator_run] ([calculator_run_classification_id], [relative_year], [is_billing_file_generating], [id]) INCLUDE ([name], [created_by], [created_at], [updated_by], [updated_at], [calculator_run_organization_data_master_id], [calculator_run_pom_data_master_id], [default_parameter_setting_master_id], [lapcap_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [calculator_run] ADD CONSTRAINT [FK_calculator_run_calculator_run_relative_years_relative_year] FOREIGN KEY ([relative_year]) REFERENCES [calculator_run_relative_years] ([relative_year]) ON DELETE NO ACTION;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_master] ADD CONSTRAINT [FK_calculator_run_organization_data_master_calculator_run_relative_years_relative_year] FOREIGN KEY ([relative_year]) REFERENCES [calculator_run_relative_years] ([relative_year]) ON DELETE NO ACTION;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [calculator_run_pom_data_master] ADD CONSTRAINT [FK_calculator_run_pom_data_master_calculator_run_relative_years_relative_year] FOREIGN KEY ([relative_year]) REFERENCES [calculator_run_relative_years] ([relative_year]) ON DELETE NO ACTION;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [default_parameter_setting_master] ADD CONSTRAINT [FK_default_parameter_setting_master_calculator_run_relative_years_relative_year] FOREIGN KEY ([relative_year]) REFERENCES [calculator_run_relative_years] ([relative_year]) ON DELETE NO ACTION;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    ALTER TABLE [lapcap_data_master] ADD CONSTRAINT [FK_lapcap_data_master_calculator_run_relative_years_relative_year] FOREIGN KEY ([relative_year]) REFERENCES [calculator_run_relative_years] ([relative_year]) ON DELETE NO ACTION;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260224105304_UseRelativeYear'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260224105304_UseRelativeYear', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260303000000_FixRecreatePomOrgDataTables'
)
BEGIN
    DROP TABLE [organisation_data];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260303000000_FixRecreatePomOrgDataTables'
)
BEGIN

                    CREATE TABLE [dbo].[organisation_data](
    	                [organisation_id] [int] NOT NULL,
    	                [subsidiary_id] [nvarchar](400) NULL,
    	                [organisation_name] [nvarchar](400) NOT NULL,
    	                [load_ts] [datetime2](7) NOT NULL,
    	                [trading_name] [nvarchar](400) NULL,
    	                [obligation_status] [nvarchar](10) NOT NULL,
    	                [submitter_id] [uniqueidentifier] NULL,
    	                [error_code] [nvarchar](max) NULL,
    	                [num_days_obligated] [int] NULL,
    	                [status_code] [nvarchar](max) NULL,
    	                [joiner_date] [nvarchar](50) NULL,
    	                [leaver_date] [nvarchar](50) NULL
                    ) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
                    
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260303000000_FixRecreatePomOrgDataTables'
)
BEGIN
    DROP TABLE [pom_data];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260303000000_FixRecreatePomOrgDataTables'
)
BEGIN

                    CREATE TABLE [dbo].[pom_data](
    	                [organisation_id] [int] NULL,
    	                [subsidiary_id] [nvarchar](400) NULL,
    	                [submission_period] [nvarchar](400) NULL,
    	                [packaging_activity] [nvarchar](400) NULL,
    	                [packaging_type] [nvarchar](400) NULL,
    	                [packaging_class] [nvarchar](400) NULL,
    	                [packaging_material] [nvarchar](max) NULL,
    	                [packaging_material_weight] [float] NULL,
    	                [load_ts] [datetime2](7) NOT NULL,
    	                [submission_period_desc] [nvarchar](max) NULL,
    	                [submitter_id] [uniqueidentifier] NULL
                    ) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
                    
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260303000000_FixRecreatePomOrgDataTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260303000000_FixRecreatePomOrgDataTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_category] = N''Aluminium-A'', [parameter_type] = N''Late reporting tonnage'', [valid_Range_to] = 999999999.999
    WHERE [parameter_unique_ref] = N''LRET-AL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_category] = N''Fibre composite-A'', [parameter_type] = N''Late reporting tonnage'', [valid_Range_to] = 999999999.999
    WHERE [parameter_unique_ref] = N''LRET-FC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_category] = N''Glass-A'', [parameter_type] = N''Late reporting tonnage'', [valid_Range_to] = 999999999.999
    WHERE [parameter_unique_ref] = N''LRET-GL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_category] = N''Other materials-A'', [parameter_type] = N''Late reporting tonnage'', [valid_Range_to] = 999999999.999
    WHERE [parameter_unique_ref] = N''LRET-OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_category] = N''Paper or card-A'', [parameter_type] = N''Late reporting tonnage'', [valid_Range_to] = 999999999.999
    WHERE [parameter_unique_ref] = N''LRET-PC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_category] = N''Plastic-A'', [parameter_type] = N''Late reporting tonnage'', [valid_Range_to] = 999999999.999
    WHERE [parameter_unique_ref] = N''LRET-PL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_category] = N''Steel-A'', [parameter_type] = N''Late reporting tonnage'', [valid_Range_to] = 999999999.999
    WHERE [parameter_unique_ref] = N''LRET-ST'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN
    EXEC(N'UPDATE [default_parameter_template_master] SET [parameter_category] = N''Wood-A'', [parameter_type] = N''Late reporting tonnage'', [valid_Range_to] = 999999999.999
    WHERE [parameter_unique_ref] = N''LRET-WD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] ON;
    EXEC(N'INSERT INTO [default_parameter_template_master] ([parameter_unique_ref], [parameter_category], [parameter_type], [valid_Range_from], [valid_Range_to])
    VALUES (N''LRET-AL-G'', N''Aluminium-G'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-AL-R'', N''Aluminium-R'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-FC-G'', N''Fibre composite-G'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-FC-R'', N''Fibre composite-R'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-GL-G'', N''Glass-G'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-GL-R'', N''Glass-R'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-OT-G'', N''Other materials-G'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-OT-R'', N''Other materials-R'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-PC-G'', N''Paper or card-G'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-PC-R'', N''Paper or card-R'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-PL-G'', N''Plastic-G'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-PL-R'', N''Plastic-R'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-ST-G'', N''Steel-G'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-ST-R'', N''Steel-R'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-WD-G'', N''Wood-G'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''LRET-WD-R'', N''Wood-R'', N''Late reporting tonnage'', 0.0, 999999999.999),
    (N''REDM-RF'', N''Modulation Factor'', N''Red modulation factor'', 1.0, 2.0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN

                    INSERT INTO default_parameter_setting_detail (default_parameter_setting_master_id, parameter_unique_ref, parameter_value)
                    SELECT u.Id, v.paramId, v.paramValue
                    FROM (SELECT Id FROM default_parameter_setting_master) u
                    CROSS JOIN (VALUES
                    ('LRET-AL-G', 0.000),
                    ('LRET-AL-R', 0.000),
                    ('LRET-FC-G', 0.000),
                    ('LRET-FC-R', 0.000),
                    ('LRET-GL-G', 0.000),
                    ('LRET-GL-R', 0.000),
                    ('LRET-OT-G', 0.000),
                    ('LRET-OT-R', 0.000),
                    ('LRET-PC-G', 0.000),
                    ('LRET-PC-R', 0.000),
                    ('LRET-PL-G', 0.000),
                    ('LRET-PL-R', 0.000),
                    ('LRET-ST-G', 0.000),
                    ('LRET-ST-R', 0.000),
                    ('LRET-WD-G', 0.000),
                    ('LRET-WD-R', 0.000),
                    ('REDM-RF', 1.000)
                    ) v(paramId, paramValue);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260311141533_AddModulationDefaultParameters'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260311141533_AddModulationDefaultParameters', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    ALTER TABLE [producer_reported_material] ADD [packaging_tonnage_amber] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    ALTER TABLE [producer_reported_material] ADD [packaging_tonnage_amber_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    ALTER TABLE [producer_reported_material] ADD [packaging_tonnage_green] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    ALTER TABLE [producer_reported_material] ADD [packaging_tonnage_green_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    ALTER TABLE [producer_reported_material] ADD [packaging_tonnage_red] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    ALTER TABLE [producer_reported_material] ADD [packaging_tonnage_red_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    ALTER TABLE [pom_data] ADD [packaging_material_subtype] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    ALTER TABLE [pom_data] ADD [ram_rag_rating] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    ALTER TABLE [calculator_run_pom_data_detail] ADD [packaging_material_subtype] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    ALTER TABLE [calculator_run_pom_data_detail] ADD [ram_rag_rating] nvarchar(max) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260316112551_AddModulationFields'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260316112551_AddModulationFields', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319164244_AddHasH1AndHasH2OrganisationData'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [has_h1] bit NOT NULL DEFAULT CAST(0 AS bit);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319164244_AddHasH1AndHasH2OrganisationData'
)
BEGIN
    ALTER TABLE [organisation_data] ADD [has_h2] bit NOT NULL DEFAULT CAST(0 AS bit);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319164244_AddHasH1AndHasH2OrganisationData'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [has_h1] bit NOT NULL DEFAULT CAST(0 AS bit);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319164244_AddHasH1AndHasH2OrganisationData'
)
BEGIN
    ALTER TABLE [calculator_run_organization_data_detail] ADD [has_h2] bit NOT NULL DEFAULT CAST(0 AS bit);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260319164244_AddHasH1AndHasH2OrganisationData'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260319164244_AddHasH1AndHasH2OrganisationData', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260401135019_AddSubmissionPeriodProducerReportedMaterialAndProjectedTable'
)
BEGIN
    ALTER TABLE [producer_reported_material] ADD [submission_period] nvarchar(400) NOT NULL DEFAULT N'';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260401135019_AddSubmissionPeriodProducerReportedMaterialAndProjectedTable'
)
BEGIN
    CREATE TABLE [producer_reported_material_projected] (
        [id] int NOT NULL IDENTITY,
        [material_id] int NOT NULL,
        [producer_detail_id] int NOT NULL,
        [packaging_type] nvarchar(400) NOT NULL,
        [packaging_tonnage] decimal(18,3) NOT NULL,
        [packaging_tonnage_red] decimal(18,3) NULL,
        [packaging_tonnage_amber] decimal(18,3) NULL,
        [packaging_tonnage_green] decimal(18,3) NULL,
        [packaging_tonnage_red_medical] decimal(18,3) NULL,
        [packaging_tonnage_amber_medical] decimal(18,3) NULL,
        [packaging_tonnage_green_medical] decimal(18,3) NULL,
        [submission_period] nvarchar(400) NOT NULL,
        CONSTRAINT [PK_producer_reported_material_projected] PRIMARY KEY ([id]),
        CONSTRAINT [FK_producer_reported_material_projected_material_material_id] FOREIGN KEY ([material_id]) REFERENCES [material] ([id]) ON DELETE CASCADE,
        CONSTRAINT [FK_producer_reported_material_projected_producer_detail_producer_detail_id] FOREIGN KEY ([producer_detail_id]) REFERENCES [producer_detail] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260401135019_AddSubmissionPeriodProducerReportedMaterialAndProjectedTable'
)
BEGIN
    CREATE INDEX [IX_producer_reported_material_projected_material_id] ON [producer_reported_material_projected] ([material_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260401135019_AddSubmissionPeriodProducerReportedMaterialAndProjectedTable'
)
BEGIN
    CREATE INDEX [IX_producer_reported_material_projected_producer_detail_id] ON [producer_reported_material_projected] ([producer_detail_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260401135019_AddSubmissionPeriodProducerReportedMaterialAndProjectedTable'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260401135019_AddSubmissionPeriodProducerReportedMaterialAndProjectedTable', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from calculator_run_billing_file_metadata where calculator_run_id in (select id from calculator_run where relative_year in (2023, 2024));
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from calculator_run_csvfile_metadata where calculator_run_id in (select id from calculator_run where relative_year in (2023, 2024));
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from country_apportionment where calculator_run_id in (select id from calculator_run where relative_year in (2023, 2024));
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from error_report where calculator_run_id in (select id from calculator_run where relative_year in (2023, 2024));
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from producer_designated_run_invoice_instruction where calculator_run_id in (select id from calculator_run where relative_year in (2023, 2024));
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from producer_detail where calculator_run_id in (select id from calculator_run where relative_year in (2023, 2024));
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from producer_invoiced_material_net_tonnage where calculator_run_id in (select id from calculator_run where relative_year in (2023, 2024));
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from producer_resultfile_suggested_billing_instruction where calculator_run_id in (select id from calculator_run where relative_year in (2023, 2024));
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    DELETE FROM calculator_run WHERE relative_year IN (2023, 2024);
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from calculator_run_organization_data_master where relative_year in (2023, 2024);
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from calculator_run_pom_data_master where relative_year in (2023, 2024);
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from lapcap_data_detail where lapcap_data_master_id in (select id from lapcap_data_master where relative_year in (2023, 2024));
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from lapcap_data_master where relative_year in (2023, 2024);
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from default_parameter_setting_detail where default_parameter_setting_master_id in (select id from default_parameter_setting_master where relative_year in (2023, 2024));
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from default_parameter_setting_master where relative_year in (2023, 2024);
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN

                    delete from calculator_run_relative_years where relative_year in (2023, 2024);
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260416083412_RemoveUnsupportedRelativeYears'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260416083412_RemoveUnsupportedRelativeYears', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602101250_AddTransformTables'
)
BEGIN
    DECLARE @var46 nvarchar(max);
    SELECT @var46 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[lapcap_data_detail]') AND [c].[name] = N'total_cost');
    IF @var46 IS NOT NULL EXEC(N'ALTER TABLE [lapcap_data_detail] DROP CONSTRAINT ' + @var46 + ';');
    ALTER TABLE [lapcap_data_detail] ALTER COLUMN [total_cost] decimal(18,3) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602101250_AddTransformTables'
)
BEGIN
    CREATE TABLE [transform_partial] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [producer_id] int NOT NULL,
        [subsidiary_id] nvarchar(100) NULL,
        [producer_name] nvarchar(400) NULL,
        [trading_name] nvarchar(400) NULL,
        [level] nvarchar(5) NOT NULL,
        [submission_year] int NOT NULL,
        [days_in_submission_year] int NOT NULL,
        [joining_date] nvarchar(50) NULL,
        [days_obligated] int NULL,
        [obligated_factor] decimal(16,12) NOT NULL,
        [material_code] nvarchar(50) NOT NULL,
        [household_tonnage] decimal(18,3) NOT NULL,
        [household_tonnage_red] decimal(18,3) NULL,
        [household_tonnage_amber] decimal(18,3) NULL,
        [household_tonnage_green] decimal(18,3) NULL,
        [household_tonnage_red_medical] decimal(18,3) NULL,
        [household_tonnage_amber_medical] decimal(18,3) NULL,
        [household_tonnage_green_medical] decimal(18,3) NULL,
        [public_bin_tonnage] decimal(18,3) NOT NULL,
        [public_bin_tonnage_red] decimal(18,3) NULL,
        [public_bin_tonnage_amber] decimal(18,3) NULL,
        [public_bin_tonnage_green] decimal(18,3) NULL,
        [public_bin_tonnage_red_medical] decimal(18,3) NULL,
        [public_bin_tonnage_amber_medical] decimal(18,3) NULL,
        [public_bin_tonnage_green_medical] decimal(18,3) NULL,
        [hdc_tonnage] decimal(18,3) NULL,
        [hdc_tonnage_red] decimal(18,3) NULL,
        [hdc_tonnage_amber] decimal(18,3) NULL,
        [hdc_tonnage_green] decimal(18,3) NULL,
        [hdc_tonnage_red_medical] decimal(18,3) NULL,
        [hdc_tonnage_amber_medical] decimal(18,3) NULL,
        [hdc_tonnage_green_medical] decimal(18,3) NULL,
        [smcw_tonnage] decimal(18,3) NOT NULL,
        CONSTRAINT [PK_transform_partial] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602101250_AddTransformTables'
)
BEGIN
    CREATE TABLE [transform_projected_h1] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [producer_id] int NOT NULL,
        [subsidiary_id] nvarchar(100) NULL,
        [material_code] nvarchar(50) NOT NULL,
        [submission_period] nvarchar(50) NOT NULL,
        [level] nvarchar(5) NOT NULL,
        [household_tonnage] decimal(18,3) NOT NULL,
        [household_tonnage_red] decimal(18,3) NOT NULL,
        [household_tonnage_amber] decimal(18,3) NOT NULL,
        [household_tonnage_green] decimal(18,3) NOT NULL,
        [household_tonnage_red_medical] decimal(18,3) NOT NULL,
        [household_tonnage_amber_medical] decimal(18,3) NOT NULL,
        [household_tonnage_green_medical] decimal(18,3) NOT NULL,
        [public_bin_tonnage] decimal(18,3) NOT NULL,
        [public_bin_tonnage_red] decimal(18,3) NOT NULL,
        [public_bin_tonnage_amber] decimal(18,3) NOT NULL,
        [public_bin_tonnage_green] decimal(18,3) NOT NULL,
        [public_bin_tonnage_red_medical] decimal(18,3) NOT NULL,
        [public_bin_tonnage_amber_medical] decimal(18,3) NOT NULL,
        [public_bin_tonnage_green_medical] decimal(18,3) NOT NULL,
        [hdc_tonnage] decimal(18,3) NULL,
        [hdc_tonnage_red] decimal(18,3) NULL,
        [hdc_tonnage_amber] decimal(18,3) NULL,
        [hdc_tonnage_green] decimal(18,3) NULL,
        [hdc_tonnage_red_medical] decimal(18,3) NULL,
        [hdc_tonnage_amber_medical] decimal(18,3) NULL,
        [hdc_tonnage_green_medical] decimal(18,3) NULL,
        [household_tonnage_without_ram] decimal(18,3) NOT NULL,
        [public_bin_tonnage_without_ram] decimal(18,3) NOT NULL,
        [hdc_tonnage_without_ram] decimal(18,3) NULL,
        [projected_household_tonnage] decimal(18,3) NOT NULL,
        [projected_household_tonnage_red] decimal(18,3) NOT NULL,
        [projected_household_tonnage_amber] decimal(18,3) NOT NULL,
        [projected_household_tonnage_green] decimal(18,3) NOT NULL,
        [projected_household_tonnage_red_medical] decimal(18,3) NOT NULL,
        [projected_household_tonnage_amber_medical] decimal(18,3) NOT NULL,
        [projected_household_tonnage_green_medical] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_red] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_amber] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_green] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_red_medical] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_amber_medical] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_green_medical] decimal(18,3) NOT NULL,
        [projected_hdc_tonnage] decimal(18,3) NULL,
        [projected_hdc_tonnage_red] decimal(18,3) NULL,
        [projected_hdc_tonnage_amber] decimal(18,3) NULL,
        [projected_hdc_tonnage_green] decimal(18,3) NULL,
        [projected_hdc_tonnage_red_medical] decimal(18,3) NULL,
        [projected_hdc_tonnage_amber_medical] decimal(18,3) NULL,
        [projected_hdc_tonnage_green_medical] decimal(18,3) NULL,
        [h2_ram_proportions_red] decimal(18,3) NOT NULL,
        [h2_ram_proportions_amber] decimal(18,3) NOT NULL,
        [h2_ram_proportions_green] decimal(18,3) NOT NULL,
        [h2_ram_proportions_red_medical] decimal(18,3) NOT NULL,
        [h2_ram_proportions_amber_medical] decimal(18,3) NOT NULL,
        [h2_ram_proportions_green_medical] decimal(18,3) NOT NULL,
        CONSTRAINT [PK_transform_projected_h1] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602101250_AddTransformTables'
)
BEGIN
    CREATE TABLE [transform_projected_h2] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [producer_id] int NOT NULL,
        [subsidiary_id] nvarchar(100) NULL,
        [material_code] nvarchar(50) NOT NULL,
        [submission_period] nvarchar(50) NOT NULL,
        [level] nvarchar(5) NOT NULL,
        [household_tonnage] decimal(18,3) NOT NULL,
        [household_tonnage_red] decimal(18,3) NOT NULL,
        [household_tonnage_amber] decimal(18,3) NOT NULL,
        [household_tonnage_green] decimal(18,3) NOT NULL,
        [household_tonnage_red_medical] decimal(18,3) NOT NULL,
        [household_tonnage_amber_medical] decimal(18,3) NOT NULL,
        [household_tonnage_green_medical] decimal(18,3) NOT NULL,
        [public_bin_tonnage] decimal(18,3) NOT NULL,
        [public_bin_tonnage_red] decimal(18,3) NOT NULL,
        [public_bin_tonnage_amber] decimal(18,3) NOT NULL,
        [public_bin_tonnage_green] decimal(18,3) NOT NULL,
        [public_bin_tonnage_red_medical] decimal(18,3) NOT NULL,
        [public_bin_tonnage_amber_medical] decimal(18,3) NOT NULL,
        [public_bin_tonnage_green_medical] decimal(18,3) NOT NULL,
        [hdc_tonnage] decimal(18,3) NULL,
        [hdc_tonnage_red] decimal(18,3) NULL,
        [hdc_tonnage_amber] decimal(18,3) NULL,
        [hdc_tonnage_green] decimal(18,3) NULL,
        [hdc_tonnage_red_medical] decimal(18,3) NULL,
        [hdc_tonnage_amber_medical] decimal(18,3) NULL,
        [hdc_tonnage_green_medical] decimal(18,3) NULL,
        [household_tonnage_without_ram] decimal(18,3) NOT NULL,
        [public_bin_tonnage_without_ram] decimal(18,3) NOT NULL,
        [hdc_tonnage_without_ram] decimal(18,3) NULL,
        [projected_household_tonnage] decimal(18,3) NOT NULL,
        [projected_household_tonnage_red] decimal(18,3) NOT NULL,
        [projected_household_tonnage_amber] decimal(18,3) NOT NULL,
        [projected_household_tonnage_green] decimal(18,3) NOT NULL,
        [projected_household_tonnage_red_medical] decimal(18,3) NOT NULL,
        [projected_household_tonnage_amber_medical] decimal(18,3) NOT NULL,
        [projected_household_tonnage_green_medical] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_red] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_amber] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_green] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_red_medical] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_amber_medical] decimal(18,3) NOT NULL,
        [projected_public_bin_tonnage_green_medical] decimal(18,3) NOT NULL,
        [projected_hdc_tonnage] decimal(18,3) NULL,
        [projected_hdc_tonnage_red] decimal(18,3) NULL,
        [projected_hdc_tonnage_amber] decimal(18,3) NULL,
        [projected_hdc_tonnage_green] decimal(18,3) NULL,
        [projected_hdc_tonnage_red_medical] decimal(18,3) NULL,
        [projected_hdc_tonnage_amber_medical] decimal(18,3) NULL,
        [projected_hdc_tonnage_green_medical] decimal(18,3) NULL,
        CONSTRAINT [PK_transform_projected_h2] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602101250_AddTransformTables'
)
BEGIN
    CREATE TABLE [transform_scaled] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [producer_id] int NOT NULL,
        [subsidiary_id] nvarchar(100) NULL,
        [producer_name] nvarchar(400) NULL,
        [trading_name] nvarchar(400) NULL,
        [submission_period] nvarchar(50) NOT NULL,
        [level] nvarchar(5) NOT NULL,
        [is_subtotal] bit NOT NULL,
        [days_in_submission_period] int NOT NULL,
        [days_in_whole_period] int NOT NULL,
        [scaled_factor] decimal(16,12) NOT NULL,
        [material_id] int NOT NULL,
        [packaging_type] nvarchar(50) NOT NULL,
        [tonnage] decimal(18,3) NOT NULL,
        [scaled_tonnage] decimal(18,3) NOT NULL,
        CONSTRAINT [PK_transform_scaled] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602101250_AddTransformTables'
)
BEGIN
    CREATE INDEX [IX_transform_partial_calculator_run_id] ON [transform_partial] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602101250_AddTransformTables'
)
BEGIN
    CREATE INDEX [IX_transform_projected_h1_calculator_run_id] ON [transform_projected_h1] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602101250_AddTransformTables'
)
BEGIN
    CREATE INDEX [IX_transform_projected_h2_calculator_run_id] ON [transform_projected_h2] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602101250_AddTransformTables'
)
BEGIN
    CREATE INDEX [IX_transform_scaled_calculator_run_id] ON [transform_scaled] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260602101250_AddTransformTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260602101250_AddTransformTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    DELETE FROM
    	dbo.calculator_run_billing_file_metadata
    WHERE
    	billing_csv_filename IS NULL OR billing_json_filename IS NULL
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    DECLARE @var47 nvarchar(max);
    SELECT @var47 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_billing_file_metadata]') AND [c].[name] = N'billing_json_filename');
    IF @var47 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_billing_file_metadata] DROP CONSTRAINT ' + @var47 + ';');
    ALTER TABLE [calculator_run_billing_file_metadata] ALTER COLUMN [billing_json_filename] nvarchar(400) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    DECLARE @var48 nvarchar(max);
    SELECT @var48 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_billing_file_metadata]') AND [c].[name] = N'billing_csv_filename');
    IF @var48 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_billing_file_metadata] DROP CONSTRAINT ' + @var48 + ';');
    ALTER TABLE [calculator_run_billing_file_metadata] ALTER COLUMN [billing_csv_filename] nvarchar(400) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    WITH ranked AS (
        SELECT
            *,
            ROW_NUMBER() OVER (
                PARTITION BY calculator_run_id
                ORDER BY id DESC
            ) AS rn
        FROM dbo.calculator_run_billing_file_metadata
    )
    DELETE FROM ranked
    WHERE rn > 1
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    DROP INDEX [IX_index_calculator_run] ON [calculator_run];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [billing_run_started_at] datetime2 NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [billing_run_status] varchar(50) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    EXEC(N'
    UPDATE
        run
    SET
        run.billing_run_status = ''Completed'',
        run.billing_run_started_at = DATEADD(MINUTE, -15, metadata.billing_file_created_date)
    FROM
        dbo.calculator_run AS run
    INNER JOIN
        dbo.calculator_run_billing_file_metadata AS metadata
        ON metadata.calculator_run_id = run.id
    WHERE
        run.billing_run_status IS NULL
    ')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    EXEC(N'UPDATE run
    SET run.billing_run_status = ''Errored''
    FROM dbo.calculator_run AS run
    WHERE run.billing_run_status IS NULL
    AND run.is_billing_file_generating = 1')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    EXEC(N'
    UPDATE
        run
    SET
        run.billing_run_status = ''None''
    FROM
        dbo.calculator_run AS run
    WHERE
        run.billing_run_status IS NULL AND
        run.calculator_run_classification_id in (1,2,3,4,5,6)
    ')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    EXEC(N'
    UPDATE
        run
    SET
        run.billing_run_status = ''Unknown''
    FROM
        dbo.calculator_run AS run
    WHERE
        run.billing_run_status IS NULL
    ')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    DECLARE @var49 nvarchar(max);
    SELECT @var49 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run]') AND [c].[name] = N'billing_run_status');
    IF @var49 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run] DROP CONSTRAINT ' + @var49 + ';');
    ALTER TABLE [calculator_run] ALTER COLUMN [billing_run_status] varchar(50) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    DECLARE @var50 nvarchar(max);
    SELECT @var50 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run]') AND [c].[name] = N'is_billing_file_generating');
    IF @var50 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run] DROP CONSTRAINT ' + @var50 + ';');
    ALTER TABLE [calculator_run] DROP COLUMN [is_billing_file_generating];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    CREATE NONCLUSTERED INDEX [IX_index_calculator_run] ON [calculator_run] ([calculator_run_classification_id], [relative_year], [billing_run_status], [id]) INCLUDE ([name], [created_by], [created_at], [updated_by], [updated_at], [calculator_run_organization_data_master_id], [calculator_run_pom_data_master_id], [default_parameter_setting_master_id], [lapcap_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260603161538_BillingRunStatus'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260603161538_BillingRunStatus', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260604163323_AmendTransformProjectedH1'
)
BEGIN
    DECLARE @var51 nvarchar(max);
    SELECT @var51 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[transform_projected_h1]') AND [c].[name] = N'h2_ram_proportions_red_medical');
    IF @var51 IS NOT NULL EXEC(N'ALTER TABLE [transform_projected_h1] DROP CONSTRAINT ' + @var51 + ';');
    ALTER TABLE [transform_projected_h1] ALTER COLUMN [h2_ram_proportions_red_medical] decimal(8,6) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260604163323_AmendTransformProjectedH1'
)
BEGIN
    DECLARE @var52 nvarchar(max);
    SELECT @var52 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[transform_projected_h1]') AND [c].[name] = N'h2_ram_proportions_red');
    IF @var52 IS NOT NULL EXEC(N'ALTER TABLE [transform_projected_h1] DROP CONSTRAINT ' + @var52 + ';');
    ALTER TABLE [transform_projected_h1] ALTER COLUMN [h2_ram_proportions_red] decimal(8,6) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260604163323_AmendTransformProjectedH1'
)
BEGIN
    DECLARE @var53 nvarchar(max);
    SELECT @var53 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[transform_projected_h1]') AND [c].[name] = N'h2_ram_proportions_green_medical');
    IF @var53 IS NOT NULL EXEC(N'ALTER TABLE [transform_projected_h1] DROP CONSTRAINT ' + @var53 + ';');
    ALTER TABLE [transform_projected_h1] ALTER COLUMN [h2_ram_proportions_green_medical] decimal(8,6) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260604163323_AmendTransformProjectedH1'
)
BEGIN
    DECLARE @var54 nvarchar(max);
    SELECT @var54 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[transform_projected_h1]') AND [c].[name] = N'h2_ram_proportions_green');
    IF @var54 IS NOT NULL EXEC(N'ALTER TABLE [transform_projected_h1] DROP CONSTRAINT ' + @var54 + ';');
    ALTER TABLE [transform_projected_h1] ALTER COLUMN [h2_ram_proportions_green] decimal(8,6) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260604163323_AmendTransformProjectedH1'
)
BEGIN
    DECLARE @var55 nvarchar(max);
    SELECT @var55 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[transform_projected_h1]') AND [c].[name] = N'h2_ram_proportions_amber_medical');
    IF @var55 IS NOT NULL EXEC(N'ALTER TABLE [transform_projected_h1] DROP CONSTRAINT ' + @var55 + ';');
    ALTER TABLE [transform_projected_h1] ALTER COLUMN [h2_ram_proportions_amber_medical] decimal(8,6) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260604163323_AmendTransformProjectedH1'
)
BEGIN
    DECLARE @var56 nvarchar(max);
    SELECT @var56 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[transform_projected_h1]') AND [c].[name] = N'h2_ram_proportions_amber');
    IF @var56 IS NOT NULL EXEC(N'ALTER TABLE [transform_projected_h1] DROP CONSTRAINT ' + @var56 + ';');
    ALTER TABLE [transform_projected_h1] ALTER COLUMN [h2_ram_proportions_amber] decimal(8,6) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260604163323_AmendTransformProjectedH1'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260604163323_AmendTransformProjectedH1', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''ENG-AL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''ENG-FC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''ENG-GL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''ENG-OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''ENG-PC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''ENG-PL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''ENG-ST'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''ENG-WD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''NI-AL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''NI-FC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''NI-GL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''NI-OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''NI-PC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''NI-PL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''NI-ST'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''NI-WD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''SCT-AL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''SCT-FC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''SCT-GL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''SCT-OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''SCT-PC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''SCT-PL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''SCT-ST'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''SCT-WD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''WLS-AL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''WLS-FC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''WLS-GL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''WLS-OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''WLS-PC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''WLS-PL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''WLS-ST'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    EXEC(N'UPDATE [lapcap_data_template_master] SET [total_cost_from] = -999999999.99
    WHERE [unique_ref] = N''WLS-WD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260608135126_AllowNegativeLapCap'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260608135126_AllowNegativeLapCap', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260616144420_AddActiveDefaultParameterAndLapcapConstraint'
)
BEGIN
    DROP INDEX [IX_lapcap_data_master_relative_year] ON [lapcap_data_master];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260616144420_AddActiveDefaultParameterAndLapcapConstraint'
)
BEGIN
    DROP INDEX [IX_default_parameter_setting_master_relative_year] ON [default_parameter_setting_master];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260616144420_AddActiveDefaultParameterAndLapcapConstraint'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UX_lapcap_data_master_active_relative_year] ON [lapcap_data_master] ([relative_year]) WHERE effective_to IS NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260616144420_AddActiveDefaultParameterAndLapcapConstraint'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [UX_default_parameter_setting_master_active_relative_year] ON [default_parameter_setting_master] ([relative_year]) WHERE effective_to IS NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260616144420_AddActiveDefaultParameterAndLapcapConstraint'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260616144420_AddActiveDefaultParameterAndLapcapConstraint', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715154551_AddCutOffDateDefaultParameter'
)
BEGIN
    DECLARE @var57 nvarchar(max);
    SELECT @var57 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[default_parameter_setting_detail]') AND [c].[name] = N'parameter_value');
    IF @var57 IS NOT NULL EXEC(N'ALTER TABLE [default_parameter_setting_detail] DROP CONSTRAINT ' + @var57 + ';');
    ALTER TABLE [default_parameter_setting_detail] ALTER COLUMN [parameter_value] nvarchar(max) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715154551_AddCutOffDateDefaultParameter'
)
BEGIN
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] ON;
    EXEC(N'INSERT INTO [default_parameter_template_master] ([parameter_unique_ref], [parameter_category], [parameter_type], [valid_Range_from], [valid_Range_to])
    VALUES (N''COFF-DT'', N''Optional Date'', N''Cut-off date'', 0.0, 0.0)');
    IF EXISTS (SELECT * FROM [sys].[identity_columns] WHERE [name] IN (N'parameter_unique_ref', N'parameter_category', N'parameter_type', N'valid_Range_from', N'valid_Range_to') AND [object_id] = OBJECT_ID(N'[default_parameter_template_master]'))
        SET IDENTITY_INSERT [default_parameter_template_master] OFF;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715154551_AddCutOffDateDefaultParameter'
)
BEGIN

                    INSERT INTO default_parameter_setting_detail
                    (
                        default_parameter_setting_master_id,
                        parameter_unique_ref,
                        parameter_value
                    )
                    SELECT
                        dpsm.Id,
                        'COFF-DT',
                        'NA'
                    FROM default_parameter_setting_master dpsm
                    WHERE NOT EXISTS
                    (
                        SELECT 1
                        FROM default_parameter_setting_detail dpsd
                        WHERE dpsd.default_parameter_setting_master_id = dpsm.Id
                        AND dpsd.parameter_unique_ref = 'COFF-DT'
                    );
                
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260715154551_AddCutOffDateDefaultParameter'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260715154551_AddCutOffDateDefaultParameter', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260716130437_AddProducerFeeTables'
)
BEGIN
    EXEC sp_rename N'[producer_reported_material_projected]', N'producer_material_packaging', 'OBJECT';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260716130437_AddProducerFeeTables'
)
BEGIN
    EXEC sp_rename N'[producer_material_packaging].[IX_producer_reported_material_projected_material_id]', N'IX_producer_material_packaging_material_id', 'INDEX';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260716130437_AddProducerFeeTables'
)
BEGIN
    EXEC sp_rename N'[producer_material_packaging].[IX_producer_reported_material_projected_producer_detail_id]', N'IX_producer_material_packaging_producer_detail_id', 'INDEX';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260716130437_AddProducerFeeTables'
)
BEGIN
    CREATE TABLE [calc_result_producer_fees] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [total] json NOT NULL,
        CONSTRAINT [PK_calc_result_producer_fees] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260716130437_AddProducerFeeTables'
)
BEGIN
    CREATE TABLE [calc_result_producer_fee_detail] (
        [id] int NOT NULL IDENTITY,
        [producer_fees_id] int NOT NULL,
        [detail] json NOT NULL,
        CONSTRAINT [PK_calc_result_producer_fee_detail] PRIMARY KEY ([id]),
        CONSTRAINT [FK_calc_result_producer_fee_detail_calc_result_producer_fees_producer_fees_id] FOREIGN KEY ([producer_fees_id]) REFERENCES [calc_result_producer_fees] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260716130437_AddProducerFeeTables'
)
BEGIN
    CREATE INDEX [IX_calc_result_producer_fee_detail_producer_fees_id] ON [calc_result_producer_fee_detail] ([producer_fees_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260716130437_AddProducerFeeTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260716130437_AddProducerFeeTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260717111524_AddModulationAndSmcw'
)
BEGIN
    CREATE TABLE [calc_result_modulation] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [green_factor] decimal(9,6) NOT NULL,
        [red_factor] decimal(6,3) NOT NULL,
        [material_modulations] json NOT NULL,
        CONSTRAINT [PK_calc_result_modulation] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260717111524_AddModulationAndSmcw'
)
BEGIN
    CREATE TABLE [calc_result_smcw] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [material_totals] json NOT NULL,
        CONSTRAINT [PK_calc_result_smcw] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260717111524_AddModulationAndSmcw'
)
BEGIN
    CREATE TABLE [calc_result_smcw_producer] (
        [id] int NOT NULL IDENTITY,
        [smcw_id] int NOT NULL,
        [producer_id] int NOT NULL,
        [subsidiary_id] nvarchar(400) NULL,
        [level] int NOT NULL,
        [material_totals] json NOT NULL,
        CONSTRAINT [PK_calc_result_smcw_producer] PRIMARY KEY ([id]),
        CONSTRAINT [FK_calc_result_smcw_producer_calc_result_smcw_smcw_id] FOREIGN KEY ([smcw_id]) REFERENCES [calc_result_smcw] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260717111524_AddModulationAndSmcw'
)
BEGIN
    CREATE INDEX [IX_calc_result_smcw_producer_smcw_id] ON [calc_result_smcw_producer] ([smcw_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260717111524_AddModulationAndSmcw'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260717111524_AddModulationAndSmcw', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260722145707_AddCostDataAndCancelledProducerTables'
)
BEGIN
    CREATE TABLE [calc_result_cancelled_producer] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [cancelled_producer] json NOT NULL,
        CONSTRAINT [PK_calc_result_cancelled_producer] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260722145707_AddCostDataAndCancelledProducerTables'
)
BEGIN
    CREATE TABLE [calc_result_comms_cost] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [comms_cost] json NOT NULL,
        CONSTRAINT [PK_calc_result_comms_cost] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260722145707_AddCostDataAndCancelledProducerTables'
)
BEGIN
    CREATE TABLE [calc_result_la_disposal_cost] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [la_disposal_cost] json NOT NULL,
        CONSTRAINT [PK_calc_result_la_disposal_cost] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260722145707_AddCostDataAndCancelledProducerTables'
)
BEGIN
    CREATE TABLE [calc_result_lapcap_data] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [lapcap] json NOT NULL,
        CONSTRAINT [PK_calc_result_lapcap_data] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260722145707_AddCostDataAndCancelledProducerTables'
)
BEGIN
    CREATE TABLE [calc_result_late_reporting_tonnage] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [late_reporting_tonnage] json NOT NULL,
        CONSTRAINT [PK_calc_result_late_reporting_tonnage] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260722145707_AddCostDataAndCancelledProducerTables'
)
BEGIN
    CREATE TABLE [calc_result_one_plus_four_apportionment] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [one_plus_four_apppointment] json NOT NULL,
        CONSTRAINT [PK_calc_result_one_plus_four_apportionment] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260722145707_AddCostDataAndCancelledProducerTables'
)
BEGIN
    CREATE TABLE [calc_result_parameter_other_cost] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [parameter_other_cost] json NOT NULL,
        CONSTRAINT [PK_calc_result_parameter_other_cost] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260722145707_AddCostDataAndCancelledProducerTables'
)
BEGIN
    CREATE INDEX [IX_calc_result_cancelled_producer_calculator_run_id] ON [calc_result_cancelled_producer] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260722145707_AddCostDataAndCancelledProducerTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260722145707_AddCostDataAndCancelledProducerTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260810155245_UpdateMaterialName'
)
BEGIN
    EXEC(N'UPDATE [material] SET [name] = N''Fibre Composite'', [description] = N''Fibre Composite''
    WHERE [code] = N''FC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260810155245_UpdateMaterialName'
)
BEGIN
    EXEC(N'UPDATE [material] SET [name] = N''Paper or Card'', [description] = N''Paper or Card''
    WHERE [code] = N''PC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260810155245_UpdateMaterialName'
)
BEGIN
    EXEC(N'UPDATE [material] SET [name] = N''Other Materials'', [description] = N''Other Materials''
    WHERE [code] = N''OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260810155245_UpdateMaterialName'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260810155245_UpdateMaterialName', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    -- 'IN THE QUEUE' (1) is not expected to exist; anything left in it is treated as errored.
    EXEC(N'
    UPDATE [calculator_run]
    SET [calculator_run_classification_id] = 5
    WHERE [calculator_run_classification_id] = 1
    ');

    -- 'FINAL RUN' (10) and 'FINAL RE-CALCULATION RUN' (11) become 'RECALCULATION RUN' (9).
    EXEC(N'
    UPDATE [calculator_run]
    SET [calculator_run_classification_id] = 9
    WHERE [calculator_run_classification_id] IN (10, 11)
    ');

    -- Their completed equivalents become 'RECALCULATION RUN COMPLETED' (12).
    EXEC(N'
    UPDATE [calculator_run]
    SET [calculator_run_classification_id] = 12
    WHERE [calculator_run_classification_id] IN (13, 14)
    ');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'DELETE FROM [calculator_run_classification]
    WHERE [id] = 1;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'DELETE FROM [calculator_run_classification]
    WHERE [id] = 10;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'DELETE FROM [calculator_run_classification]
    WHERE [id] = 11;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'DELETE FROM [calculator_run_classification]
    WHERE [id] = 13;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'DELETE FROM [calculator_run_classification]
    WHERE [id] = 14;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_by] = N''System User''
    WHERE [id] = 2;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_by] = N''System User''
    WHERE [id] = 3;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_by] = N''System User''
    WHERE [id] = 4;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_by] = N''System User''
    WHERE [id] = 5;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_by] = N''System User''
    WHERE [id] = 8;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [created_by] = N''System User'', [status] = N''RECALCULATION RUN''
    WHERE [id] = 9;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    EXEC(N'UPDATE [calculator_run_classification] SET [status] = N''RECALCULATION RUN COMPLETED''
    WHERE [id] = 12;
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260917104423_RemoveFinalRunClassifications'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260917104423_RemoveFinalRunClassifications', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260928111801_UpdateHistoricRunData'
)
BEGIN
    EXEC(N'UPDATE calculator_run_organization_data_detail SET obligation_status = ''O'' WHERE obligation_status = ''''');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260928111801_UpdateHistoricRunData'
)
BEGIN
    EXEC(N'
                -- ============================================================
                -- STEP 1: all producer_reported_material rows needing a submission_period split
                -- ============================================================
                DROP TABLE IF EXISTS ##historic_rows;

                SELECT
                    prm.id                              AS producer_reported_material_id,
                    prm.producer_detail_id,
                    prm.material_id,
                    prm.packaging_type,
                    pd.producer_id                      AS organisation_id,
                    pd.subsidiary_id,
                    cr.calculator_run_pom_data_master_id,
                    cr.calculator_run_organization_data_master_id,
                    m.code                              AS material_code
                INTO ##historic_rows
                FROM producer_reported_material prm
                JOIN producer_detail pd ON pd.id = prm.producer_detail_id
                JOIN calculator_run cr ON cr.id = pd.calculator_run_id
                JOIN material m ON m.id = prm.material_id
                WHERE prm.submission_period = ''''

                -- ============================================================
                -- STEP 2: obligated producer/submitter
                -- ============================================================
                DROP TABLE IF EXISTS ##obligated_submitters;

                WITH producers AS (
                    SELECT DISTINCT
                        producer_detail_id, organisation_id, subsidiary_id, calculator_run_organization_data_master_id
                    FROM ##historic_rows
                ),
                candidates AS (
                    SELECT DISTINCT
                        p.producer_detail_id,
                        codd.submitter_id
                    FROM producers p
                    JOIN calculator_run_organization_data_detail codd
                        ON codd.calculator_run_organization_data_master_id = p.calculator_run_organization_data_master_id
                    AND codd.organisation_id = p.organisation_id
                    AND ISNULL(codd.subsidiary_id, '''') = ISNULL(p.subsidiary_id, '''')
                    WHERE codd.obligation_status = ''O''
                )
                SELECT producer_detail_id, submitter_id
                INTO ##obligated_submitters
                FROM (
                    SELECT *, COUNT(*) OVER (PARTITION BY producer_detail_id) AS obligated_submitter_count
                    FROM candidates
                ) c
                WHERE obligated_submitter_count = 1;

                -- ============================================================
                -- STEP 3: split resolved rows by submission_period
                -- ============================================================
                DROP TABLE IF EXISTS ##rows_to_insert;

                SELECT
                    hr.producer_reported_material_id,
                    hr.material_id,
                    hr.producer_detail_id,
                    hr.packaging_type,
                    pomd.submission_period,
                    CAST(ROUND(SUM(pomd.packaging_material_weight) / 1000.0, 3) AS decimal(18,3))                                                       AS packaging_tonnage,
                    CAST(ROUND(SUM(CASE WHEN pomd.ram_rag_rating = ''R''   THEN pomd.packaging_material_weight ELSE 0 END) / 1000.0, 3) AS decimal(18,3)) AS packaging_tonnage_red,
                    CAST(ROUND(SUM(CASE WHEN pomd.ram_rag_rating = ''A''   THEN pomd.packaging_material_weight ELSE 0 END) / 1000.0, 3) AS decimal(18,3)) AS packaging_tonnage_amber,
                    CAST(ROUND(SUM(CASE WHEN pomd.ram_rag_rating = ''G''   THEN pomd.packaging_material_weight ELSE 0 END) / 1000.0, 3) AS decimal(18,3)) AS packaging_tonnage_green,
                    CAST(ROUND(SUM(CASE WHEN pomd.ram_rag_rating = ''R-M'' THEN pomd.packaging_material_weight ELSE 0 END) / 1000.0, 3) AS decimal(18,3)) AS packaging_tonnage_red_medical,
                    CAST(ROUND(SUM(CASE WHEN pomd.ram_rag_rating = ''A-M'' THEN pomd.packaging_material_weight ELSE 0 END) / 1000.0, 3) AS decimal(18,3)) AS packaging_tonnage_amber_medical,
                    CAST(ROUND(SUM(CASE WHEN pomd.ram_rag_rating = ''G-M'' THEN pomd.packaging_material_weight ELSE 0 END) / 1000.0, 3) AS decimal(18,3)) AS packaging_tonnage_green_medical
                INTO ##rows_to_insert
                FROM ##historic_rows hr
                JOIN ##obligated_submitters os ON os.producer_detail_id = hr.producer_detail_id
                JOIN calculator_run_pom_data_detail pomd
                    ON pomd.calculator_run_pom_data_master_id = hr.calculator_run_pom_data_master_id
                AND pomd.organisation_id = hr.organisation_id
                AND ISNULL(pomd.subsidiary_id, '''') = ISNULL(hr.subsidiary_id, '''')
                AND pomd.packaging_type = hr.packaging_type
                AND pomd.packaging_material = hr.material_code
                AND ISNULL(pomd.submitter_id, ''00000000-0000-0000-0000-000000000000'') = ISNULL(os.submitter_id, ''00000000-0000-0000-0000-000000000000'')
                WHERE pomd.submission_period IS NOT NULL
                GROUP BY
                    hr.producer_reported_material_id, hr.material_id, hr.producer_detail_id,
                    hr.packaging_type, pomd.submission_period;

                -- ============================================================
                -- STEP 4: write - every historic (summed) row is
                -- removed; only rows the current logic can actually derive get replaced.
                -- ============================================================
                DELETE prm
                FROM producer_reported_material prm
                JOIN ##historic_rows hr ON hr.producer_reported_material_id = prm.id;

                INSERT INTO producer_reported_material
                    (material_id, producer_detail_id, packaging_type, packaging_tonnage,
                    packaging_tonnage_red, packaging_tonnage_amber, packaging_tonnage_green,
                    packaging_tonnage_red_medical, packaging_tonnage_amber_medical, packaging_tonnage_green_medical,
                    submission_period)
                SELECT
                    material_id, producer_detail_id, packaging_type, packaging_tonnage,
                    packaging_tonnage_red, packaging_tonnage_amber, packaging_tonnage_green,
                    packaging_tonnage_red_medical, packaging_tonnage_amber_medical, packaging_tonnage_green_medical,
                    submission_period
                FROM ##rows_to_insert;
                ');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260928111801_UpdateHistoricRunData'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260928111801_UpdateHistoricRunData', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261026125521_AddDisplayOrderToMaterial'
)
BEGIN
    ALTER TABLE [material] ADD [display_order] int NOT NULL DEFAULT 0;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261026125521_AddDisplayOrderToMaterial'
)
BEGIN
    EXEC(N'UPDATE [material] SET [display_order] = 1
    WHERE [code] = N''AL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261026125521_AddDisplayOrderToMaterial'
)
BEGIN
    EXEC(N'UPDATE [material] SET [display_order] = 2
    WHERE [code] = N''FC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261026125521_AddDisplayOrderToMaterial'
)
BEGIN
    EXEC(N'UPDATE [material] SET [display_order] = 3
    WHERE [code] = N''GL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261026125521_AddDisplayOrderToMaterial'
)
BEGIN
    EXEC(N'UPDATE [material] SET [display_order] = 4
    WHERE [code] = N''PC'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261026125521_AddDisplayOrderToMaterial'
)
BEGIN
    EXEC(N'UPDATE [material] SET [display_order] = 5
    WHERE [code] = N''PL'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261026125521_AddDisplayOrderToMaterial'
)
BEGIN
    EXEC(N'UPDATE [material] SET [display_order] = 6
    WHERE [code] = N''ST'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261026125521_AddDisplayOrderToMaterial'
)
BEGIN
    EXEC(N'UPDATE [material] SET [display_order] = 7
    WHERE [code] = N''WD'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261026125521_AddDisplayOrderToMaterial'
)
BEGIN
    EXEC(N'UPDATE [material] SET [display_order] = 8
    WHERE [code] = N''OT'';
    SELECT @@ROWCOUNT');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261026125521_AddDisplayOrderToMaterial'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261026125521_AddDisplayOrderToMaterial', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    ALTER TABLE [calculator_run] DROP CONSTRAINT [FK_calculator_run_calculator_run_classification_calculator_run_classification_id];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    DROP TABLE [calculator_run_classification];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [calculation_run_status] varchar(50) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [is_billing_file_shared] bit NOT NULL DEFAULT CAST(0 AS bit);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [billing_file_shared_by] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [billing_file_shared_at] datetime2 NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    EXEC sp_rename N'[calculator_run].[calculator_run_classification_id]', N'classification', 'COLUMN';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    DROP INDEX [IX_index_calculator_run] ON [calculator_run];
    DECLARE @var58 nvarchar(max);
    SELECT @var58 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run]') AND [c].[name] = N'classification');
    IF @var58 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run] DROP CONSTRAINT ' + @var58 + ';');
    ALTER TABLE [calculator_run] ALTER COLUMN [classification] varchar(50) NOT NULL;
    CREATE NONCLUSTERED INDEX [IX_index_calculator_run] ON [calculator_run] ([classification], [relative_year], [billing_run_status], [id]) INCLUDE ([name], [created_by], [created_at], [updated_by], [updated_at], [calculator_run_organization_data_master_id], [calculator_run_pom_data_master_id], [default_parameter_setting_master_id], [lapcap_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    EXEC(N'
    UPDATE
        run
    SET
        run.classification = map.classification,
        run.calculation_run_status = map.calculation_run_status,
        run.is_billing_file_shared = map.is_billing_file_shared
    FROM
        dbo.calculator_run AS run
    INNER JOIN
        (VALUES
            (''2'',  ''None'',          ''Started'',   0), -- RUNNING
            (''3'',  ''None'',          ''Completed'', 0), -- UNCLASSIFIED
            (''4'',  ''Test'',          ''Completed'', 0), -- TEST RUN
            (''5'',  ''None'',          ''Errored'',   0), -- ERROR
            (''6'',  ''Deleted'',       ''Completed'', 0), -- DELETED
            (''7'',  ''Initial'',       ''Completed'', 1), -- INITIAL RUN COMPLETED
            (''8'',  ''Initial'',       ''Completed'', 0), -- INITIAL RUN
            (''9'',  ''Recalculation'', ''Completed'', 0), -- RECALCULATION RUN
            (''12'', ''Recalculation'', ''Completed'', 1)  -- RECALCULATION RUN COMPLETED
        ) AS map (legacy_id, classification, calculation_run_status, is_billing_file_shared)
        ON map.legacy_id = run.classification
    ')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    EXEC(N'
    UPDATE
        dbo.calculator_run
    SET
        classification = ''Unknown'',
        calculation_run_status = ''Unknown''
    WHERE
        calculation_run_status IS NULL
    ')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    EXEC(N'
    UPDATE
        run
    SET
        run.billing_file_shared_by = metadata.billing_file_authorised_by,
        run.billing_file_shared_at = metadata.billing_file_authorised_date
    FROM
        dbo.calculator_run AS run
    CROSS APPLY
        (
            SELECT TOP (1)
                m.billing_file_authorised_by,
                m.billing_file_authorised_date
            FROM
                dbo.calculator_run_billing_file_metadata AS m
            WHERE
                m.calculator_run_id = run.id
                AND m.billing_file_authorised_date IS NOT NULL
            ORDER BY
                m.billing_file_authorised_date DESC,
                m.id DESC
        ) AS metadata
    WHERE
        run.is_billing_file_shared = 1
    ')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    DECLARE @var59 nvarchar(max);
    SELECT @var59 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run]') AND [c].[name] = N'calculation_run_status');
    IF @var59 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run] DROP CONSTRAINT ' + @var59 + ';');
    ALTER TABLE [calculator_run] ALTER COLUMN [calculation_run_status] varchar(50) NOT NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    DECLARE @var60 nvarchar(max);
    SELECT @var60 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_billing_file_metadata]') AND [c].[name] = N'billing_file_authorised_by');
    IF @var60 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_billing_file_metadata] DROP CONSTRAINT ' + @var60 + ';');
    ALTER TABLE [calculator_run_billing_file_metadata] DROP COLUMN [billing_file_authorised_by];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    DECLARE @var61 nvarchar(max);
    SELECT @var61 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run_billing_file_metadata]') AND [c].[name] = N'billing_file_authorised_date');
    IF @var61 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run_billing_file_metadata] DROP CONSTRAINT ' + @var61 + ';');
    ALTER TABLE [calculator_run_billing_file_metadata] DROP COLUMN [billing_file_authorised_date];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    EXEC(N'
    UPDATE
        dbo.calculator_run
    SET
        billing_run_status = ''Started''
    WHERE
        billing_run_status = ''Running''
    ')
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261027000000_SplitRunClassification'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261027000000_SplitRunClassification', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    ALTER TABLE [producer_detail] ADD [joiner_date] nvarchar(50) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    ALTER TABLE [producer_detail] ADD [leaver_date] nvarchar(50) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    ALTER TABLE [producer_detail] ADD [num_days_obligated] int NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    ALTER TABLE [producer_detail] ADD [status_code] nvarchar(400) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    ALTER TABLE [calculator_run] ADD [org_pom_data_loaded_at] datetime2 NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    CREATE TABLE [calculator_run_organisation] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [organisation_id] int NOT NULL,
        [subsidiary_id] nvarchar(400) NULL,
        [organisation_name] nvarchar(400) NOT NULL,
        [trading_name] nvarchar(400) NULL,
        [num_days_obligated] int NULL,
        [joiner_date] nvarchar(50) NULL,
        [leaver_date] nvarchar(50) NULL,
        [status_code] nvarchar(max) NULL,
        [is_error] bit NOT NULL,
        CONSTRAINT [PK_calculator_run_organisation] PRIMARY KEY ([id]),
        CONSTRAINT [FK_calculator_run_organisation_calculator_run_calculator_run_id] FOREIGN KEY ([calculator_run_id]) REFERENCES [calculator_run] ([id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    CREATE INDEX [IX_calculator_run_organisation_calculator_run_id] ON [calculator_run_organisation] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN

                    EXEC(N'
                        UPDATE r
                        SET org_pom_data_loaded_at = m.created_at
                        FROM calculator_run r
                        INNER JOIN calculator_run_organization_data_master m
                            ON m.id = r.calculator_run_organization_data_master_id;
                    ');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    EXEC(N'
                    INSERT INTO calculator_run_organisation
                        (calculator_run_id, organisation_id, subsidiary_id, organisation_name,
                         trading_name, num_days_obligated, joiner_date, leaver_date,
                         status_code, is_error)
                    SELECT
                        r.id, d.organisation_id, d.subsidiary_id, d.organisation_name,
                        d.trading_name, d.num_days_obligated, d.joiner_date, d.leaver_date,
                        d.status_code,
                        CASE WHEN d.obligation_status = ''E'' THEN 1 ELSE 0 END
                    FROM calculator_run_organization_data_detail d
                    INNER JOIN calculator_run r
                        ON r.calculator_run_organization_data_master_id = d.calculator_run_organization_data_master_id;');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN

                    EXEC(N'
                        UPDATE pd
                        SET num_days_obligated = d.num_days_obligated,
                            status_code = d.status_code,
                            joiner_date = d.joiner_date,
                            leaver_date = d.leaver_date
                        FROM producer_detail pd
                        INNER JOIN calculator_run r
                            ON r.id = pd.calculator_run_id
                        INNER JOIN calculator_run_organization_data_detail d
                            ON d.calculator_run_organization_data_master_id = r.calculator_run_organization_data_master_id
                           AND d.organisation_id = pd.producer_id
                           AND ISNULL(d.subsidiary_id, '''') = ISNULL(pd.subsidiary_id, '''')
                           AND d.obligation_status = ''O'';
                    ');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    EXEC sp_rename N'calculator_run_organization_data_detail', N'calculator_run_organization_data_detail_bk';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    EXEC sp_rename N'calculator_run_pom_data_detail', N'calculator_run_pom_data_detail_bk';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    EXEC sp_rename N'calculator_run_organization_data_master', N'calculator_run_organization_data_master_bk';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    EXEC sp_rename N'calculator_run_pom_data_master', N'calculator_run_pom_data_master_bk';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    EXEC(N'SELECT * INTO calculator_run_bk FROM calculator_run;');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    ALTER TABLE [calculator_run] DROP CONSTRAINT [FK_calculator_run_calculator_run_organization_data_master_calculator_run_organization_data_master_id];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    ALTER TABLE [calculator_run] DROP CONSTRAINT [FK_calculator_run_calculator_run_pom_data_master_calculator_run_pom_data_master_id];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    DROP INDEX [IX_calculator_run_calculator_run_organization_data_master_id] ON [calculator_run];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    DROP INDEX [IX_calculator_run_calculator_run_pom_data_master_id] ON [calculator_run];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    DROP INDEX [IX_index_calculator_run] ON [calculator_run];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    DECLARE @var62 nvarchar(max);
    SELECT @var62 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run]') AND [c].[name] = N'calculator_run_organization_data_master_id');
    IF @var62 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run] DROP CONSTRAINT ' + @var62 + ';');
    ALTER TABLE [calculator_run] DROP COLUMN [calculator_run_organization_data_master_id];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    DECLARE @var63 nvarchar(max);
    SELECT @var63 = QUOTENAME([d].[name])
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[calculator_run]') AND [c].[name] = N'calculator_run_pom_data_master_id');
    IF @var63 IS NOT NULL EXEC(N'ALTER TABLE [calculator_run] DROP CONSTRAINT ' + @var63 + ';');
    ALTER TABLE [calculator_run] DROP COLUMN [calculator_run_pom_data_master_id];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    CREATE NONCLUSTERED INDEX [IX_index_calculator_run] ON [calculator_run] ([classification], [relative_year], [billing_run_status], [id]) INCLUDE ([name], [created_by], [created_at], [updated_by], [updated_at], [default_parameter_setting_master_id], [lapcap_data_master_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    DROP TABLE [organisation_data];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    DROP TABLE [pom_data];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN

                    CREATE TABLE [data_api_load_organisations] (
                        [id] int NOT NULL IDENTITY,
                        [organisation_id] int NOT NULL,
                        [subsidiary_id] nvarchar(400) NULL,
                        [submitter_id] nvarchar(400) NULL,
                        [organisation_name] nvarchar(400) NOT NULL,
                        [trading_name] nvarchar(400) NULL,
                        [status_code] nvarchar(400) NULL,
                        [leaver_date] nvarchar(50) NULL,
                        [joiner_date] nvarchar(50) NULL,
                        [regulator_status] nvarchar(50) NOT NULL,
                        [obligation_status] nvarchar(10) NULL,
                        [num_days_obligated] smallint NULL,
                        [error_code] nvarchar(max) NULL,
                        [submission_period_year] int NOT NULL,
                        [has_h1] bit NOT NULL,
                        [has_h2] bit NOT NULL,
                        [file_name] nvarchar(400) NULL,
                        [is_resubmission] bit NOT NULL,
                        [created_date_time] datetime2 NULL,
                        [load_ts] datetime2 NOT NULL,
                        CONSTRAINT [PK_data_api_load_organisations] PRIMARY KEY ([id])
                    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN

                    CREATE TABLE [data_api_load_poms] (
                        [id] bigint NOT NULL IDENTITY,
                        [organisation_id] int NOT NULL,
                        [subsidiary_id] nvarchar(400) NULL,
                        [submitter_id] nvarchar(400) NULL,
                        [submission_period] nvarchar(400) NOT NULL,
                        [submission_period_desc] nvarchar(400) NULL,
                        [packaging_activity] nvarchar(400) NULL,
                        [packaging_type] nvarchar(400) NULL,
                        [packaging_class] nvarchar(400) NULL,
                        [packaging_material] nvarchar(400) NULL,
                        [packaging_material_subtype] nvarchar(400) NULL,
                        [packaging_material_weight] float NULL,
                        [ram_rag_rating] nvarchar(50) NULL,
                        [file_name] nvarchar(400) NULL,
                        [is_resubmission] bit NOT NULL,
                        [created_date_time] datetime2 NULL,
                        [load_ts] datetime2 NOT NULL,
                        CONSTRAINT [PK_data_api_load_poms] PRIMARY KEY ([id])
                    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261102000000_DataApiSchemaChanges'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261102000000_DataApiSchemaChanges', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261103000000_AddOrganisationSizeToDataApiLoadTables'
)
BEGIN
    ALTER TABLE [data_api_load_organisations] ADD [organisation_size] nvarchar(10) NOT NULL CONSTRAINT [DF_data_api_load_organisations_organisation_size] DEFAULT '';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261103000000_AddOrganisationSizeToDataApiLoadTables'
)
BEGIN
    ALTER TABLE [data_api_load_organisations] DROP CONSTRAINT [DF_data_api_load_organisations_organisation_size];
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261103000000_AddOrganisationSizeToDataApiLoadTables'
)
BEGIN
    ALTER TABLE [data_api_load_poms]          ADD [organisation_size] nvarchar(10) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261103000000_AddOrganisationSizeToDataApiLoadTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261103000000_AddOrganisationSizeToDataApiLoadTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261104000000_NullableRegulatorStatusOnDataApiLoadTables'
)
BEGIN
    ALTER TABLE [data_api_load_organisations] ALTER COLUMN [regulator_status] nvarchar(50) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261104000000_NullableRegulatorStatusOnDataApiLoadTables'
)
BEGIN
    ALTER TABLE [data_api_load_poms]          ADD [regulator_status] nvarchar(50) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261104000000_NullableRegulatorStatusOnDataApiLoadTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261104000000_NullableRegulatorStatusOnDataApiLoadTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261105000000_AddTruncateProceduresForDataApiLoadTables'
)
BEGIN
    IF HAS_PERMS_BY_NAME(NULL, N'DATABASE', N'CONTROL') = 1
    BEGIN
        EXEC(N'CREATE PROCEDURE dbo.TruncateDataApiLoadOrganisations WITH EXECUTE AS OWNER AS TRUNCATE TABLE dbo.data_api_load_organisations;');
        EXEC(N'CREATE PROCEDURE dbo.TruncateDataApiLoadPoms WITH EXECUTE AS OWNER AS TRUNCATE TABLE dbo.data_api_load_poms;');

        DECLARE @grants nvarchar(max) = (
            SELECT STRING_AGG(CONVERT(nvarchar(max),
                N'GRANT EXECUTE ON dbo.TruncateDataApiLoadOrganisations TO ' + name + N'; '
                + N'GRANT EXECUTE ON dbo.TruncateDataApiLoadPoms TO ' + name + N';'), N' ')
            FROM sys.database_principals
            WHERE name IN (
                N'DEVRWDWEBWA1422', N'DEVRWDWEBWA2422', N'DEVRWDWEBWA3422', N'DEVRWDWEBWA4422',
                N'DEVRWDWEBWA7422', N'DEVRWDWEBWA8422', N'DEVRWDWEBWA9422', N'DEVRWDWEBWAE422',
                N'DEVRWDWEBWAF422', N'TSTRWDWEBWA1422', N'PRERWDWEBWA1422', N'PRERWDWEBWA2422',
                N'PRDRWDWEBWA1422'));

        EXEC(@grants);
    END
    ELSE
        PRINT N'Skipped creating the DataApi load table truncate procedures: the login does not have CONTROL on the database.';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261105000000_AddTruncateProceduresForDataApiLoadTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261105000000_AddTruncateProceduresForDataApiLoadTables', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_producer_fees] ADD [total_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_producer_fees_total_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_producer_fees] SET [total_converted] = CONVERT(nvarchar(max), [total]);'');
                    ALTER TABLE [calc_result_producer_fees] DROP CONSTRAINT [DF_calc_result_producer_fees_total_converted];
                    ALTER TABLE [calc_result_producer_fees] DROP COLUMN [total];
                    EXEC sp_rename N''[calc_result_producer_fees].[total_converted]'', N''total'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_producer_fee_detail] ADD [detail_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_producer_fee_detail_detail_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_producer_fee_detail] SET [detail_converted] = CONVERT(nvarchar(max), [detail]);'');
                    ALTER TABLE [calc_result_producer_fee_detail] DROP CONSTRAINT [DF_calc_result_producer_fee_detail_detail_converted];
                    ALTER TABLE [calc_result_producer_fee_detail] DROP COLUMN [detail];
                    EXEC sp_rename N''[calc_result_producer_fee_detail].[detail_converted]'', N''detail'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_modulation] ADD [material_modulations_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_modulation_material_modulations_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_modulation] SET [material_modulations_converted] = CONVERT(nvarchar(max), [material_modulations]);'');
                    ALTER TABLE [calc_result_modulation] DROP CONSTRAINT [DF_calc_result_modulation_material_modulations_converted];
                    ALTER TABLE [calc_result_modulation] DROP COLUMN [material_modulations];
                    EXEC sp_rename N''[calc_result_modulation].[material_modulations_converted]'', N''material_modulations'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_smcw] ADD [material_totals_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_smcw_material_totals_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_smcw] SET [material_totals_converted] = CONVERT(nvarchar(max), [material_totals]);'');
                    ALTER TABLE [calc_result_smcw] DROP CONSTRAINT [DF_calc_result_smcw_material_totals_converted];
                    ALTER TABLE [calc_result_smcw] DROP COLUMN [material_totals];
                    EXEC sp_rename N''[calc_result_smcw].[material_totals_converted]'', N''material_totals'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_smcw_producer] ADD [material_totals_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_smcw_producer_material_totals_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_smcw_producer] SET [material_totals_converted] = CONVERT(nvarchar(max), [material_totals]);'');
                    ALTER TABLE [calc_result_smcw_producer] DROP CONSTRAINT [DF_calc_result_smcw_producer_material_totals_converted];
                    ALTER TABLE [calc_result_smcw_producer] DROP COLUMN [material_totals];
                    EXEC sp_rename N''[calc_result_smcw_producer].[material_totals_converted]'', N''material_totals'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_cancelled_producer] ADD [cancelled_producer_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_cancelled_producer_cancelled_producer_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_cancelled_producer] SET [cancelled_producer_converted] = CONVERT(nvarchar(max), [cancelled_producer]);'');
                    ALTER TABLE [calc_result_cancelled_producer] DROP CONSTRAINT [DF_calc_result_cancelled_producer_cancelled_producer_converted];
                    ALTER TABLE [calc_result_cancelled_producer] DROP COLUMN [cancelled_producer];
                    EXEC sp_rename N''[calc_result_cancelled_producer].[cancelled_producer_converted]'', N''cancelled_producer'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_comms_cost] ADD [comms_cost_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_comms_cost_comms_cost_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_comms_cost] SET [comms_cost_converted] = CONVERT(nvarchar(max), [comms_cost]);'');
                    ALTER TABLE [calc_result_comms_cost] DROP CONSTRAINT [DF_calc_result_comms_cost_comms_cost_converted];
                    ALTER TABLE [calc_result_comms_cost] DROP COLUMN [comms_cost];
                    EXEC sp_rename N''[calc_result_comms_cost].[comms_cost_converted]'', N''comms_cost'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_la_disposal_cost] ADD [la_disposal_cost_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_la_disposal_cost_la_disposal_cost_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_la_disposal_cost] SET [la_disposal_cost_converted] = CONVERT(nvarchar(max), [la_disposal_cost]);'');
                    ALTER TABLE [calc_result_la_disposal_cost] DROP CONSTRAINT [DF_calc_result_la_disposal_cost_la_disposal_cost_converted];
                    ALTER TABLE [calc_result_la_disposal_cost] DROP COLUMN [la_disposal_cost];
                    EXEC sp_rename N''[calc_result_la_disposal_cost].[la_disposal_cost_converted]'', N''la_disposal_cost'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_lapcap_data] ADD [lapcap_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_lapcap_data_lapcap_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_lapcap_data] SET [lapcap_converted] = CONVERT(nvarchar(max), [lapcap]);'');
                    ALTER TABLE [calc_result_lapcap_data] DROP CONSTRAINT [DF_calc_result_lapcap_data_lapcap_converted];
                    ALTER TABLE [calc_result_lapcap_data] DROP COLUMN [lapcap];
                    EXEC sp_rename N''[calc_result_lapcap_data].[lapcap_converted]'', N''lapcap'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_late_reporting_tonnage] ADD [late_reporting_tonnage_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_late_reporting_tonnage_late_reporting_tonnage_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_late_reporting_tonnage] SET [late_reporting_tonnage_converted] = CONVERT(nvarchar(max), [late_reporting_tonnage]);'');
                    ALTER TABLE [calc_result_late_reporting_tonnage] DROP CONSTRAINT [DF_calc_result_late_reporting_tonnage_late_reporting_tonnage_converted];
                    ALTER TABLE [calc_result_late_reporting_tonnage] DROP COLUMN [late_reporting_tonnage];
                    EXEC sp_rename N''[calc_result_late_reporting_tonnage].[late_reporting_tonnage_converted]'', N''late_reporting_tonnage'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_one_plus_four_apportionment] ADD [one_plus_four_apppointment_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_one_plus_four_apportionment_one_plus_four_apppointment_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_one_plus_four_apportionment] SET [one_plus_four_apppointment_converted] = CONVERT(nvarchar(max), [one_plus_four_apppointment]);'');
                    ALTER TABLE [calc_result_one_plus_four_apportionment] DROP CONSTRAINT [DF_calc_result_one_plus_four_apportionment_one_plus_four_apppointment_converted];
                    ALTER TABLE [calc_result_one_plus_four_apportionment] DROP COLUMN [one_plus_four_apppointment];
                    EXEC sp_rename N''[calc_result_one_plus_four_apportionment].[one_plus_four_apppointment_converted]'', N''one_plus_four_apppointment'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    EXEC(N'
                    ALTER TABLE [calc_result_parameter_other_cost] ADD [parameter_other_cost_converted] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL CONSTRAINT [DF_calc_result_parameter_other_cost_parameter_other_cost_converted] DEFAULT ''{}'';
                    EXEC(N''UPDATE [calc_result_parameter_other_cost] SET [parameter_other_cost_converted] = CONVERT(nvarchar(max), [parameter_other_cost]);'');
                    ALTER TABLE [calc_result_parameter_other_cost] DROP CONSTRAINT [DF_calc_result_parameter_other_cost_parameter_other_cost_converted];
                    ALTER TABLE [calc_result_parameter_other_cost] DROP COLUMN [parameter_other_cost];
                    EXEC sp_rename N''[calc_result_parameter_other_cost].[parameter_other_cost_converted]'', N''parameter_other_cost'', N''COLUMN'';');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261109000000_StoreJsonColumnsAsUtf8Varchar'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261109000000_StoreJsonColumnsAsUtf8Varchar', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110000000_RemoveProjectedProducersNotShown'
)
BEGIN
    EXEC(N'
                    DROP TABLE IF EXISTS #complete_ram_producers;

                    SELECT calculator_run_id, producer_id
                    INTO #complete_ram_producers
                    FROM (
                        SELECT calculator_run_id, producer_id, household_tonnage_without_ram, public_bin_tonnage_without_ram, hdc_tonnage_without_ram FROM transform_projected_h1
                        UNION ALL
                        SELECT calculator_run_id, producer_id, household_tonnage_without_ram, public_bin_tonnage_without_ram, hdc_tonnage_without_ram FROM transform_projected_h2
                    ) projected
                    GROUP BY calculator_run_id, producer_id
                    HAVING MAX(CASE WHEN household_tonnage_without_ram > 0 OR public_bin_tonnage_without_ram > 0 OR ISNULL(hdc_tonnage_without_ram, 0) > 0 THEN 1 ELSE 0 END) = 0;

                    SELECT h1.* INTO transform_projected_h1_bk FROM transform_projected_h1 h1
                    JOIN #complete_ram_producers c ON c.calculator_run_id = h1.calculator_run_id AND c.producer_id = h1.producer_id;

                    SELECT h2.* INTO transform_projected_h2_bk FROM transform_projected_h2 h2
                    JOIN #complete_ram_producers c ON c.calculator_run_id = h2.calculator_run_id AND c.producer_id = h2.producer_id;

                    DELETE h1 FROM transform_projected_h1 h1 JOIN transform_projected_h1_bk bk ON bk.id = h1.id;
                    DELETE h2 FROM transform_projected_h2 h2 JOIN transform_projected_h2_bk bk ON bk.id = h2.id;

                    DROP TABLE #complete_ram_producers;
                ');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261110000000_RemoveProjectedProducersNotShown'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261110000000_RemoveProjectedProducersNotShown', N'10.0.11');
END;

COMMIT;
GO

BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE x
    SET lapcap = JSON_MODIFY(JSON_MODIFY(x.lapcap,
        ''$.Total'', JSON_QUERY(t.total_json)),
        ''$.CountryApportionment'', JSON_QUERY(a.apportionment_json))
    FROM dbo.calc_result_lapcap_data x
    CROSS APPLY (
        SELECT CAST(ISNULL(SUM(m.England), 0)         AS decimal(20, 3)) AS England,
               CAST(ISNULL(SUM(m.Wales), 0)           AS decimal(20, 3)) AS Wales,
               CAST(ISNULL(SUM(m.Scotland), 0)        AS decimal(20, 3)) AS Scotland,
               CAST(ISNULL(SUM(m.NorthernIreland), 0) AS decimal(20, 3)) AS NorthernIreland
        FROM OPENJSON(x.lapcap, ''$.MaterialCosts'') WITH (
            England         decimal(20, 3) ''$.Cost.England'',
            Wales           decimal(20, 3) ''$.Cost.Wales'',
            Scotland        decimal(20, 3) ''$.Cost.Scotland'',
            NorthernIreland decimal(20, 3) ''$.Cost.NorthernIreland'') m
    ) s
    CROSS APPLY (SELECT CAST(s.England + s.Wales + s.Scotland + s.NorthernIreland AS decimal(20, 3)) AS uk) u
    CROSS APPLY (
        SELECT (SELECT s.England, s.Wales, s.Scotland, s.NorthernIreland FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS total_json
    ) t
    CROSS APPLY (
        SELECT (
            SELECT CASE WHEN u.uk = 0 THEN 0 ELSE CAST(s.England         * 100 AS decimal(19, 3)) / CAST(u.uk AS decimal(15, 3)) END AS England,
                   CASE WHEN u.uk = 0 THEN 0 ELSE CAST(s.Wales           * 100 AS decimal(19, 3)) / CAST(u.uk AS decimal(15, 3)) END AS Wales,
                   CASE WHEN u.uk = 0 THEN 0 ELSE CAST(s.Scotland        * 100 AS decimal(19, 3)) / CAST(u.uk AS decimal(15, 3)) END AS Scotland,
                   CASE WHEN u.uk = 0 THEN 0 ELSE CAST(s.NorthernIreland * 100 AS decimal(19, 3)) / CAST(u.uk AS decimal(15, 3)) END AS NorthernIreland
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        ) AS apportionment_json
    ) a
    WHERE JSON_QUERY(x.lapcap, ''$.Total'') IS NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE x
    SET late_reporting_tonnage = JSON_MODIFY(x.late_reporting_tonnage, ''$.Total'', JSON_QUERY(t.total_json))
    FROM dbo.calc_result_late_reporting_tonnage x
    CROSS APPLY (
        SELECT (
            SELECT ISNULL(SUM(m.Total), 0) AS Total,
                   ISNULL(SUM(m.Red), 0)   AS Red,
                   ISNULL(SUM(m.Amber), 0) AS Amber,
                   ISNULL(SUM(m.Green), 0) AS Green
            FROM OPENJSON(x.late_reporting_tonnage, ''$.MaterialTonnages'') WITH (
                Total decimal(24, 6) ''$.Detail.Total'',
                Red   decimal(24, 6) ''$.Detail.Red'',
                Amber decimal(24, 6) ''$.Detail.Amber'',
                Green decimal(24, 6) ''$.Detail.Green'') m
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        ) AS total_json
    ) t
    WHERE JSON_QUERY(x.late_reporting_tonnage, ''$.Total'') IS NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE x
    SET la_disposal_cost = JSON_MODIFY(JSON_MODIFY(x.la_disposal_cost,
        ''$.MaterialCosts'', JSON_QUERY(a.materials_json)),
        ''$.Total'', JSON_QUERY(t.total_json))
    FROM dbo.calc_result_la_disposal_cost x
    CROSS APPLY (
        SELECT ''['' + ISNULL(STRING_AGG(CAST(JSON_MODIFY(JSON_MODIFY(m.value,
                    ''$.Detail.TotalTonnage'', d.TotalTonnage),
                    ''$.Detail.DisposalCostPricePerTonne'', d.DisposalCostPricePerTonne) AS nvarchar(max)), '','')
                    WITHIN GROUP (ORDER BY m.ord), '''') + '']'' AS materials_json,
               ISNULL(SUM(v.England), 0)         AS England,
               ISNULL(SUM(v.Wales), 0)           AS Wales,
               ISNULL(SUM(v.Scotland), 0)        AS Scotland,
               ISNULL(SUM(v.NorthernIreland), 0) AS NorthernIreland,
               ISNULL(SUM(v.Household), 0)       AS Household,
               ISNULL(SUM(v.PublicBin), 0)       AS PublicBin,
               ISNULL(SUM(v.DrinkContainers), 0) AS DrinkContainers,
               ISNULL(SUM(v.LateReporting), 0)   AS LateReporting,
               ISNULL(SUM(v.Smcw), 0)            AS Smcw
        FROM (SELECT CAST([key] AS int) AS ord, value FROM OPENJSON(x.la_disposal_cost, ''$.MaterialCosts'')) m
        CROSS APPLY OPENJSON(m.value, ''$.Detail'') WITH (
            England         decimal(20, 3) ''$.Cost.England'',
            Wales           decimal(20, 3) ''$.Cost.Wales'',
            Scotland        decimal(20, 3) ''$.Cost.Scotland'',
            NorthernIreland decimal(20, 3) ''$.Cost.NorthernIreland'',
            Household       decimal(24, 6) ''$.HouseholdPackagingWasteTonnage'',
            PublicBin       decimal(24, 6) ''$.PublicBinTonnage'',
            DrinkContainers decimal(24, 6) ''$.HouseholdDrinkContainersTonnage'',
            LateReporting   decimal(24, 6) ''$.LateReportingTonnage'',
            Smcw            decimal(24, 6) ''$.ActionedSelfManagedConsumerWasteTonnage'') v
        CROSS APPLY (
            SELECT CAST(v.LateReporting + v.Household + v.PublicBin + v.DrinkContainers - ISNULL(v.Smcw, 0) AS decimal(24, 6)) AS TotalTonnage,
                   CAST(v.England + v.Wales + v.Scotland + v.NorthernIreland AS decimal(20, 3)) AS Cost
        ) c
        CROSS APPLY (
            SELECT c.TotalTonnage,
                   CASE WHEN c.TotalTonnage = 0 THEN NULL ELSE ROUND(c.Cost / c.TotalTonnage, 4) END AS DisposalCostPricePerTonne
        ) d
    ) a
    CROSS APPLY (
        SELECT CAST(a.LateReporting + a.Household + a.PublicBin + a.DrinkContainers - a.Smcw AS decimal(24, 6)) AS TotalTonnage,
               CAST(a.England + a.Wales + a.Scotland + a.NorthernIreland AS decimal(20, 3)) AS Cost
    ) tc
    CROSS APPLY (
        SELECT (
            SELECT a.England         AS [Cost.England],
                   a.Wales           AS [Cost.Wales],
                   a.Scotland        AS [Cost.Scotland],
                   a.NorthernIreland AS [Cost.NorthernIreland],
                   a.Household       AS HouseholdPackagingWasteTonnage,
                   a.PublicBin       AS PublicBinTonnage,
                   a.DrinkContainers AS HouseholdDrinkContainersTonnage,
                   a.LateReporting   AS LateReportingTonnage,
                   a.Smcw            AS ActionedSelfManagedConsumerWasteTonnage,
                   tc.TotalTonnage   AS TotalTonnage,
                   CASE WHEN tc.TotalTonnage = 0 THEN NULL ELSE ROUND(tc.Cost / tc.TotalTonnage, 4) END AS DisposalCostPricePerTonne
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        ) AS total_json
    ) t
    WHERE JSON_QUERY(x.la_disposal_cost, ''$.Total'') IS NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'SELECT id, comms_cost INTO dbo.calc_result_comms_cost_bk FROM dbo.calc_result_comms_cost');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE x
    SET comms_cost = JSON_MODIFY(JSON_MODIFY(x.comms_cost,
        ''$.MaterialCosts'', JSON_QUERY(a.materials_json)),
        ''$.Total'', JSON_QUERY(t.total_json))
    FROM dbo.calc_result_comms_cost x
    CROSS APPLY (
        SELECT ''['' + ISNULL(STRING_AGG(CAST(JSON_MODIFY(JSON_MODIFY(m.value,
                    ''$.CommsCost.TotalTonnage'', d.TotalTonnage),
                    ''$.CommsCost.PricePerTonne'', d.PricePerTonne) AS nvarchar(max)), '','')
                    WITHIN GROUP (ORDER BY m.ord), '''') + '']'' AS materials_json,
               ISNULL(SUM(v.England), 0)         AS England,
               ISNULL(SUM(v.Wales), 0)           AS Wales,
               ISNULL(SUM(v.Scotland), 0)        AS Scotland,
               ISNULL(SUM(v.NorthernIreland), 0) AS NorthernIreland,
               ISNULL(SUM(v.TotalCost), 0)       AS TotalCost,
               ISNULL(SUM(v.Household), 0)       AS Household,
               ISNULL(SUM(v.PublicBin), 0)       AS PublicBin,
               ISNULL(SUM(v.DrinksContainers), 0) AS DrinksContainers,
               ISNULL(SUM(v.LateReporting), 0)   AS LateReporting
        FROM (SELECT CAST([key] AS int) AS ord, value FROM OPENJSON(x.comms_cost, ''$.MaterialCosts'')) m
        CROSS APPLY OPENJSON(m.value, ''$.CommsCost'') WITH (
            England          decimal(38, 28) ''$.Cost.England'',
            Wales            decimal(38, 28) ''$.Cost.Wales'',
            Scotland         decimal(38, 28) ''$.Cost.Scotland'',
            NorthernIreland  decimal(38, 28) ''$.Cost.NorthernIreland'',
            TotalCost        decimal(20, 3)  ''$.TotalCost'',
            Household        decimal(24, 6)  ''$.HouseholdPackagingWasteTonnage'',
            PublicBin        decimal(24, 6)  ''$.PublicBinTonnage'',
            DrinksContainers decimal(24, 6)  ''$.HouseholdDrinksContainersTonnage'',
            LateReporting    decimal(24, 6)  ''$.LateReportingTonnage'') v
        CROSS APPLY (
            SELECT CAST(v.Household + v.LateReporting + v.PublicBin + v.DrinksContainers AS decimal(24, 6)) AS TotalTonnage
        ) c
        CROSS APPLY (
            SELECT c.TotalTonnage,
                   CASE WHEN c.TotalTonnage = 0 THEN 0 ELSE ROUND(v.TotalCost / c.TotalTonnage, 4) END AS PricePerTonne
        ) d
    ) a
    CROSS APPLY (
        SELECT CAST(a.Household + a.LateReporting + a.PublicBin + a.DrinksContainers AS decimal(24, 6)) AS TotalTonnage,
               CAST(a.TotalCost AS decimal(20, 3)) AS TotalCost
    ) tc
    CROSS APPLY (
        SELECT (
            SELECT a.England          AS [Cost.England],
                   a.Wales            AS [Cost.Wales],
                   a.Scotland         AS [Cost.Scotland],
                   a.NorthernIreland  AS [Cost.NorthernIreland],
                   a.TotalCost        AS TotalCost,
                   a.Household        AS HouseholdPackagingWasteTonnage,
                   a.PublicBin        AS PublicBinTonnage,
                   a.DrinksContainers AS HouseholdDrinksContainersTonnage,
                   a.LateReporting    AS LateReportingTonnage,
                   tc.TotalTonnage    AS TotalTonnage,
                   CASE WHEN tc.TotalTonnage = 0 THEN 0 ELSE ROUND(tc.TotalCost / tc.TotalTonnage, 4) END AS PricePerTonne
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        ) AS total_json
    ) t
    WHERE JSON_QUERY(x.comms_cost, ''$.Total'') IS NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE x
    SET one_plus_four_apppointment = JSON_MODIFY(JSON_MODIFY(x.one_plus_four_apppointment,
        ''$.TotalOnePlusFour'', JSON_QUERY(t.total_json)),
        ''$.OnePlusFourApportionment'', JSON_QUERY(COALESCE(c.apportionment_json, a.apportionment_json)))
    FROM dbo.calc_result_one_plus_four_apportionment x
    CROSS APPLY OPENJSON(x.one_plus_four_apppointment) WITH (
        LaEngland           decimal(20, 3) ''$.LaDisposalCost.England'',
        LaWales             decimal(20, 3) ''$.LaDisposalCost.Wales'',
        LaScotland          decimal(20, 3) ''$.LaDisposalCost.Scotland'',
        LaNorthernIreland   decimal(20, 3) ''$.LaDisposalCost.NorthernIreland'',
        PrepEngland         decimal(20, 3) ''$.LADataPrepCharge.England'',
        PrepWales           decimal(20, 3) ''$.LADataPrepCharge.Wales'',
        PrepScotland        decimal(20, 3) ''$.LADataPrepCharge.Scotland'',
        PrepNorthernIreland decimal(20, 3) ''$.LADataPrepCharge.NorthernIreland'') v
    CROSS APPLY (
        SELECT CAST(v.LaEngland         + v.PrepEngland         AS decimal(20, 3)) AS England,
               CAST(v.LaWales           + v.PrepWales           AS decimal(20, 3)) AS Wales,
               CAST(v.LaScotland        + v.PrepScotland        AS decimal(20, 3)) AS Scotland,
               CAST(v.LaNorthernIreland + v.PrepNorthernIreland AS decimal(20, 3)) AS NorthernIreland
    ) s
    CROSS APPLY (SELECT CAST(s.England + s.Wales + s.Scotland + s.NorthernIreland AS decimal(20, 3)) AS uk) u
    CROSS APPLY (
        SELECT (SELECT s.England, s.Wales, s.Scotland, s.NorthernIreland FOR JSON PATH, WITHOUT_ARRAY_WRAPPER) AS total_json
    ) t
    OUTER APPLY (
        SELECT TOP 1 JSON_QUERY(cc.comms_cost, ''$.OnePlusFourApportionment'') AS apportionment_json
        FROM dbo.calc_result_comms_cost cc
        WHERE cc.calculator_run_id = x.calculator_run_id
        ORDER BY cc.id
    ) c
    CROSS APPLY (
        SELECT (
            SELECT CASE WHEN u.uk = 0 THEN 0 ELSE CAST(s.England         * 100 AS decimal(19, 3)) / CAST(u.uk AS decimal(15, 3)) END AS England,
                   CASE WHEN u.uk = 0 THEN 0 ELSE CAST(s.Wales           * 100 AS decimal(19, 3)) / CAST(u.uk AS decimal(15, 3)) END AS Wales,
                   CASE WHEN u.uk = 0 THEN 0 ELSE CAST(s.Scotland        * 100 AS decimal(19, 3)) / CAST(u.uk AS decimal(15, 3)) END AS Scotland,
                   CASE WHEN u.uk = 0 THEN 0 ELSE CAST(s.NorthernIreland * 100 AS decimal(19, 3)) / CAST(u.uk AS decimal(15, 3)) END AS NorthernIreland
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        ) AS apportionment_json
    ) a
    WHERE JSON_QUERY(x.one_plus_four_apppointment, ''$.TotalOnePlusFour'') IS NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [calc_result_modulation] ADD [total] varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE x
    SET material_modulations = a.materials_json,
        total = t.total_json
    FROM dbo.calc_result_modulation x
    CROSS APPLY (
        SELECT ''['' + ISNULL(STRING_AGG(CAST(JSON_MODIFY(m.value,
                    ''$.ModulationDetail.TotalMaterialTonnages'', v.Red + v.Amber + v.Green) AS nvarchar(max)), '','')
                    WITHIN GROUP (ORDER BY m.ord), '''') + '']'' AS materials_json,
               ISNULL(SUM(v.Red), 0)                  AS Red,
               ISNULL(SUM(v.Amber), 0)                AS Amber,
               ISNULL(SUM(v.Green), 0)                AS Green,
               ISNULL(SUM(v.Red + v.Amber + v.Green), 0) AS Total,
               ISNULL(SUM(v.RedAtAmber), 0)           AS RedAtAmber,
               ISNULL(SUM(v.GreenAtAmber), 0)         AS GreenAtAmber
        FROM (SELECT CAST([key] AS int) AS ord, value FROM OPENJSON(x.material_modulations)) m
        CROSS APPLY OPENJSON(m.value, ''$.ModulationDetail'') WITH (
            Red          decimal(24, 6) ''$.RedMaterialTonnages'',
            Amber        decimal(24, 6) ''$.AmberMaterialTonnages'',
            Green        decimal(24, 6) ''$.GreenMaterialTonnages'',
            RedAtAmber   decimal(20, 3)   ''$.TotalRedMaterialAtAmberDisposalCost'',
            GreenAtAmber decimal(20, 3)   ''$.TotalGreenMaterialAtAmberDisposalCost'') v
    ) a
    CROSS APPLY (
        SELECT (
            SELECT a.Red          AS RedMaterialTonnages,
                   a.Amber        AS AmberMaterialTonnages,
                   a.Green        AS GreenMaterialTonnages,
                   a.Total        AS TotalMaterialTonnages,
                   a.RedAtAmber   AS TotalRedMaterialAtAmberDisposalCost,
                   a.GreenAtAmber AS TotalGreenMaterialAtAmberDisposalCost
            FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
        ) AS total_json
    ) t
    WHERE x.total IS NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'ALTER TABLE dbo.calc_result_modulation ALTER COLUMN total varchar(max) COLLATE Latin1_General_100_CI_AS_SC_UTF8 NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'EXEC sp_rename N''dbo.PK_transform_scaled'', N''PK_transform_scaled_bk'', N''OBJECT''');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC sp_rename N'[transform_scaled].[IX_transform_scaled_calculator_run_id]', N'IX_transform_scaled_bk_calculator_run_id', 'INDEX';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC sp_rename N'[transform_scaled]', N'transform_scaled_bk', 'OBJECT';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    CREATE TABLE [transform_scaled] (
        [id] int NOT NULL IDENTITY,
        [calculator_run_id] int NOT NULL,
        [producer_id] int NOT NULL,
        [subsidiary_id] nvarchar(100) NULL,
        [producer_name] nvarchar(400) NULL,
        [trading_name] nvarchar(400) NULL,
        [submission_period] nvarchar(50) NOT NULL,
        [level] nvarchar(5) NOT NULL,
        [is_subtotal] bit NOT NULL,
        [is_total] bit NOT NULL,
        [days_in_submission_period] int NOT NULL,
        [days_in_whole_period] int NOT NULL,
        [scaled_factor] decimal(16,12) NOT NULL,
        [material_code] nvarchar(50) NOT NULL,
        [household_tonnage] decimal(18,3) NOT NULL,
        [public_bin_tonnage] decimal(18,3) NOT NULL,
        [hdc_tonnage] decimal(18,3) NOT NULL,
        [total_reported_tonnage] decimal(18,3) NOT NULL,
        [smcw_tonnage] decimal(18,3) NOT NULL,
        [net_reported_tonnage] decimal(18,3) NOT NULL,
        [scaled_household_tonnage] decimal(18,3) NOT NULL,
        [scaled_public_bin_tonnage] decimal(18,3) NOT NULL,
        [scaled_hdc_tonnage] decimal(18,3) NOT NULL,
        [scaled_total_reported_tonnage] decimal(18,3) NOT NULL,
        [scaled_smcw_tonnage] decimal(18,3) NOT NULL,
        [scaled_net_reported_tonnage] decimal(18,3) NOT NULL,
        CONSTRAINT [PK_transform_scaled] PRIMARY KEY ([id])
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    CREATE INDEX [IX_transform_scaled_calculator_run_id] ON [transform_scaled] ([calculator_run_id]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'INSERT INTO dbo.transform_scaled (
        calculator_run_id, producer_id, subsidiary_id, producer_name, trading_name, submission_period, level,
        is_subtotal, is_total, days_in_submission_period, days_in_whole_period, scaled_factor, material_code,
        household_tonnage, public_bin_tonnage, hdc_tonnage, total_reported_tonnage, smcw_tonnage, net_reported_tonnage,
        scaled_household_tonnage, scaled_public_bin_tonnage, scaled_hdc_tonnage, scaled_total_reported_tonnage, scaled_smcw_tonnage, scaled_net_reported_tonnage)
    SELECT p.calculator_run_id, p.producer_id, p.subsidiary_id, p.producer_name, p.trading_name, p.submission_period, p.level,
           p.is_subtotal, 0, p.days_in_submission_period, p.days_in_whole_period, p.scaled_factor, p.material_code,
           p.hh, p.pb, p.hdc, p.hh + p.pb + p.hdc, p.cw, p.hh + p.pb + p.hdc - p.cw,
           p.scaled_hh, p.scaled_pb, p.scaled_hdc, p.scaled_hh + p.scaled_pb + p.scaled_hdc, p.scaled_cw, p.scaled_hh + p.scaled_pb + p.scaled_hdc - p.scaled_cw
    FROM (
        SELECT b.calculator_run_id, b.producer_id, b.subsidiary_id, b.producer_name, b.trading_name, b.submission_period, b.level,
               b.is_subtotal, b.days_in_submission_period, b.days_in_whole_period, b.scaled_factor, m.code AS material_code,
               ISNULL(SUM(CASE WHEN b.packaging_type = ''HH'' THEN b.tonnage END), 0)                         AS hh,
               ISNULL(SUM(CASE WHEN b.packaging_type = ''PB'' THEN b.tonnage END), 0)                         AS pb,
               ISNULL(SUM(CASE WHEN b.packaging_type = ''HDC'' AND m.code = ''GL'' THEN b.tonnage END), 0)        AS hdc,
               ISNULL(SUM(CASE WHEN b.packaging_type = ''CW'' THEN b.tonnage END), 0)                         AS cw,
               ISNULL(SUM(CASE WHEN b.packaging_type = ''HH'' THEN b.scaled_tonnage END), 0)                  AS scaled_hh,
               ISNULL(SUM(CASE WHEN b.packaging_type = ''PB'' THEN b.scaled_tonnage END), 0)                  AS scaled_pb,
               ISNULL(SUM(CASE WHEN b.packaging_type = ''HDC'' AND m.code = ''GL'' THEN b.scaled_tonnage END), 0) AS scaled_hdc,
               ISNULL(SUM(CASE WHEN b.packaging_type = ''CW'' THEN b.scaled_tonnage END), 0)                  AS scaled_cw
        FROM dbo.transform_scaled_bk b
        JOIN dbo.material m ON m.id = b.material_id
        GROUP BY b.calculator_run_id, b.producer_id, b.subsidiary_id, b.producer_name, b.trading_name, b.submission_period, b.level,
                 b.is_subtotal, b.days_in_submission_period, b.days_in_whole_period, b.scaled_factor, m.code
    ) p');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'INSERT INTO dbo.transform_scaled (
        calculator_run_id, producer_id, subsidiary_id, producer_name, trading_name, submission_period, level,
        is_subtotal, is_total, days_in_submission_period, days_in_whole_period, scaled_factor, material_code,
        household_tonnage, public_bin_tonnage, hdc_tonnage, total_reported_tonnage, smcw_tonnage, net_reported_tonnage,
        scaled_household_tonnage, scaled_public_bin_tonnage, scaled_hdc_tonnage, scaled_total_reported_tonnage, scaled_smcw_tonnage, scaled_net_reported_tonnage)
    SELECT calculator_run_id, 0, NULL, NULL, NULL, '''', '''',
           0, 1, 0, 0, 0, material_code,
           SUM(household_tonnage), SUM(public_bin_tonnage), SUM(hdc_tonnage), SUM(total_reported_tonnage), SUM(smcw_tonnage), SUM(net_reported_tonnage),
           SUM(scaled_household_tonnage), SUM(scaled_public_bin_tonnage), SUM(scaled_hdc_tonnage), SUM(scaled_total_reported_tonnage), SUM(scaled_smcw_tonnage), SUM(scaled_net_reported_tonnage)
    FROM dbo.transform_scaled
    WHERE is_subtotal = 0 AND is_total = 0
    GROUP BY calculator_run_id, material_code');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE c
    SET h2_ram_proportions_red           = p.h2_ram_proportions_red,
        h2_ram_proportions_amber         = p.h2_ram_proportions_amber,
        h2_ram_proportions_green         = p.h2_ram_proportions_green,
        h2_ram_proportions_red_medical   = p.h2_ram_proportions_red_medical,
        h2_ram_proportions_amber_medical = p.h2_ram_proportions_amber_medical,
        h2_ram_proportions_green_medical = p.h2_ram_proportions_green_medical
    FROM dbo.transform_projected_h1 c
    JOIN dbo.transform_projected_h1 p
      ON p.calculator_run_id = c.calculator_run_id
     AND p.producer_id = c.producer_id
     AND p.material_code = c.material_code
     AND p.level = ''1''
    WHERE c.level <> ''1''');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_household_tonnage] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_household_tonnage_red] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_household_tonnage_amber] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_household_tonnage_green] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_household_tonnage_red_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_household_tonnage_amber_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_household_tonnage_green_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_public_bin_tonnage] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_public_bin_tonnage_red] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_public_bin_tonnage_amber] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_public_bin_tonnage_green] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_public_bin_tonnage_red_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_public_bin_tonnage_amber_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_public_bin_tonnage_green_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_hdc_tonnage] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_hdc_tonnage_red] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_hdc_tonnage_amber] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_hdc_tonnage_green] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_hdc_tonnage_red_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_hdc_tonnage_amber_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_hdc_tonnage_green_medical] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_smcw_tonnage] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE t
    SET partial_household_tonnage = CASE WHEN fees.has_rows = 1 THEN ISNULL(f.household, 0) ELSE CASE WHEN t.household_tonnage_red IS NOT NULL THEN ROUND(t.household_tonnage_red * t.obligated_factor, 3) + ROUND(t.household_tonnage_amber * t.obligated_factor, 3) + ROUND(t.household_tonnage_green * t.obligated_factor, 3) + ROUND(t.household_tonnage_red_medical * t.obligated_factor, 3) + ROUND(t.household_tonnage_amber_medical * t.obligated_factor, 3) + ROUND(t.household_tonnage_green_medical * t.obligated_factor, 3) ELSE ROUND(t.household_tonnage * t.obligated_factor, 3) END END,
        partial_household_tonnage_red = CASE WHEN t.household_tonnage_red IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.household_red, 0) ELSE ROUND(t.household_tonnage_red * t.obligated_factor, 3) END,
        partial_household_tonnage_amber = CASE WHEN t.household_tonnage_amber IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.household_amber, 0) ELSE ROUND(t.household_tonnage_amber * t.obligated_factor, 3) END,
        partial_household_tonnage_green = CASE WHEN t.household_tonnage_green IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.household_green, 0) ELSE ROUND(t.household_tonnage_green * t.obligated_factor, 3) END,
        partial_household_tonnage_red_medical = CASE WHEN t.household_tonnage_red_medical IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.household_red_medical, 0) ELSE ROUND(t.household_tonnage_red_medical * t.obligated_factor, 3) END,
        partial_household_tonnage_amber_medical = CASE WHEN t.household_tonnage_amber_medical IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.household_amber_medical, 0) ELSE ROUND(t.household_tonnage_amber_medical * t.obligated_factor, 3) END,
        partial_household_tonnage_green_medical = CASE WHEN t.household_tonnage_green_medical IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.household_green_medical, 0) ELSE ROUND(t.household_tonnage_green_medical * t.obligated_factor, 3) END,
        partial_public_bin_tonnage = CASE WHEN fees.has_rows = 1 THEN ISNULL(f.public_bin, 0) ELSE CASE WHEN t.public_bin_tonnage_red IS NOT NULL THEN ROUND(t.public_bin_tonnage_red * t.obligated_factor, 3) + ROUND(t.public_bin_tonnage_amber * t.obligated_factor, 3) + ROUND(t.public_bin_tonnage_green * t.obligated_factor, 3) + ROUND(t.public_bin_tonnage_red_medical * t.obligated_factor, 3) + ROUND(t.public_bin_tonnage_amber_medical * t.obligated_factor, 3) + ROUND(t.public_bin_tonnage_green_medical * t.obligated_factor, 3) ELSE ROUND(t.public_bin_tonnage * t.obligated_factor, 3) END END,
        partial_public_bin_tonnage_red = CASE WHEN t.public_bin_tonnage_red IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.public_bin_red, 0) ELSE ROUND(t.public_bin_tonnage_red * t.obligated_factor, 3) END,
        partial_public_bin_tonnage_amber = CASE WHEN t.public_bin_tonnage_amber IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.public_bin_amber, 0) ELSE ROUND(t.public_bin_tonnage_amber * t.obligated_factor, 3) END,
        partial_public_bin_tonnage_green = CASE WHEN t.public_bin_tonnage_green IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.public_bin_green, 0) ELSE ROUND(t.public_bin_tonnage_green * t.obligated_factor, 3) END,
        partial_public_bin_tonnage_red_medical = CASE WHEN t.public_bin_tonnage_red_medical IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.public_bin_red_medical, 0) ELSE ROUND(t.public_bin_tonnage_red_medical * t.obligated_factor, 3) END,
        partial_public_bin_tonnage_amber_medical = CASE WHEN t.public_bin_tonnage_amber_medical IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.public_bin_amber_medical, 0) ELSE ROUND(t.public_bin_tonnage_amber_medical * t.obligated_factor, 3) END,
        partial_public_bin_tonnage_green_medical = CASE WHEN t.public_bin_tonnage_green_medical IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.public_bin_green_medical, 0) ELSE ROUND(t.public_bin_tonnage_green_medical * t.obligated_factor, 3) END,
        partial_hdc_tonnage = CASE WHEN fees.has_rows = 1 THEN CASE WHEN t.hdc_tonnage IS NULL THEN NULL ELSE ISNULL(f.hdc, 0) END ELSE CASE WHEN t.hdc_tonnage_red IS NOT NULL THEN ROUND(t.hdc_tonnage_red * t.obligated_factor, 3) + ROUND(t.hdc_tonnage_amber * t.obligated_factor, 3) + ROUND(t.hdc_tonnage_green * t.obligated_factor, 3) + ROUND(t.hdc_tonnage_red_medical * t.obligated_factor, 3) + ROUND(t.hdc_tonnage_amber_medical * t.obligated_factor, 3) + ROUND(t.hdc_tonnage_green_medical * t.obligated_factor, 3) WHEN t.hdc_tonnage IS NULL THEN NULL ELSE ROUND(t.hdc_tonnage * t.obligated_factor, 3) END END,
        partial_hdc_tonnage_red = CASE WHEN t.hdc_tonnage_red IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.hdc_red, 0) ELSE ROUND(t.hdc_tonnage_red * t.obligated_factor, 3) END,
        partial_hdc_tonnage_amber = CASE WHEN t.hdc_tonnage_amber IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.hdc_amber, 0) ELSE ROUND(t.hdc_tonnage_amber * t.obligated_factor, 3) END,
        partial_hdc_tonnage_green = CASE WHEN t.hdc_tonnage_green IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.hdc_green, 0) ELSE ROUND(t.hdc_tonnage_green * t.obligated_factor, 3) END,
        partial_hdc_tonnage_red_medical = CASE WHEN t.hdc_tonnage_red_medical IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.hdc_red_medical, 0) ELSE ROUND(t.hdc_tonnage_red_medical * t.obligated_factor, 3) END,
        partial_hdc_tonnage_amber_medical = CASE WHEN t.hdc_tonnage_amber_medical IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.hdc_amber_medical, 0) ELSE ROUND(t.hdc_tonnage_amber_medical * t.obligated_factor, 3) END,
        partial_hdc_tonnage_green_medical = CASE WHEN t.hdc_tonnage_green_medical IS NULL THEN NULL WHEN fees.has_rows = 1 THEN ISNULL(f.hdc_green_medical, 0) ELSE ROUND(t.hdc_tonnage_green_medical * t.obligated_factor, 3) END,
        partial_smcw_tonnage = CASE WHEN fees.has_rows = 1 THEN ISNULL(f.smcw, 0) ELSE ROUND(t.smcw_tonnage * t.obligated_factor, 3) END
    FROM dbo.transform_partial t
    OUTER APPLY (
        SELECT MIN(pd.id) AS producer_detail_id
        FROM dbo.producer_detail pd
        WHERE pd.calculator_run_id = t.calculator_run_id AND pd.producer_id = t.producer_id
          AND ISNULL(pd.subsidiary_id, '''') = ISNULL(t.subsidiary_id, '''')
    ) d
    OUTER APPLY (
        SELECT CASE WHEN EXISTS (SELECT 1 FROM dbo.producer_material_packaging x WHERE x.producer_detail_id = d.producer_detail_id) THEN 1 ELSE 0 END AS has_rows
    ) fees
    OUTER APPLY (
        SELECT SUM(CASE WHEN pmp.packaging_type = ''HH'' THEN pmp.packaging_tonnage END) AS household,
               SUM(CASE WHEN pmp.packaging_type = ''HH'' THEN pmp.packaging_tonnage_red END) AS household_red,
               SUM(CASE WHEN pmp.packaging_type = ''HH'' THEN pmp.packaging_tonnage_amber END) AS household_amber,
               SUM(CASE WHEN pmp.packaging_type = ''HH'' THEN pmp.packaging_tonnage_green END) AS household_green,
               SUM(CASE WHEN pmp.packaging_type = ''HH'' THEN pmp.packaging_tonnage_red_medical END) AS household_red_medical,
               SUM(CASE WHEN pmp.packaging_type = ''HH'' THEN pmp.packaging_tonnage_amber_medical END) AS household_amber_medical,
               SUM(CASE WHEN pmp.packaging_type = ''HH'' THEN pmp.packaging_tonnage_green_medical END) AS household_green_medical,
               SUM(CASE WHEN pmp.packaging_type = ''PB'' THEN pmp.packaging_tonnage END) AS public_bin,
               SUM(CASE WHEN pmp.packaging_type = ''PB'' THEN pmp.packaging_tonnage_red END) AS public_bin_red,
               SUM(CASE WHEN pmp.packaging_type = ''PB'' THEN pmp.packaging_tonnage_amber END) AS public_bin_amber,
               SUM(CASE WHEN pmp.packaging_type = ''PB'' THEN pmp.packaging_tonnage_green END) AS public_bin_green,
               SUM(CASE WHEN pmp.packaging_type = ''PB'' THEN pmp.packaging_tonnage_red_medical END) AS public_bin_red_medical,
               SUM(CASE WHEN pmp.packaging_type = ''PB'' THEN pmp.packaging_tonnage_amber_medical END) AS public_bin_amber_medical,
               SUM(CASE WHEN pmp.packaging_type = ''PB'' THEN pmp.packaging_tonnage_green_medical END) AS public_bin_green_medical,
               SUM(CASE WHEN pmp.packaging_type = ''HDC'' THEN pmp.packaging_tonnage END) AS hdc,
               SUM(CASE WHEN pmp.packaging_type = ''HDC'' THEN pmp.packaging_tonnage_red END) AS hdc_red,
               SUM(CASE WHEN pmp.packaging_type = ''HDC'' THEN pmp.packaging_tonnage_amber END) AS hdc_amber,
               SUM(CASE WHEN pmp.packaging_type = ''HDC'' THEN pmp.packaging_tonnage_green END) AS hdc_green,
               SUM(CASE WHEN pmp.packaging_type = ''HDC'' THEN pmp.packaging_tonnage_red_medical END) AS hdc_red_medical,
               SUM(CASE WHEN pmp.packaging_type = ''HDC'' THEN pmp.packaging_tonnage_amber_medical END) AS hdc_amber_medical,
               SUM(CASE WHEN pmp.packaging_type = ''HDC'' THEN pmp.packaging_tonnage_green_medical END) AS hdc_green_medical,
               SUM(CASE WHEN pmp.packaging_type = ''CW'' THEN pmp.packaging_tonnage END) AS smcw
        FROM dbo.producer_material_packaging pmp
        JOIN dbo.material m ON m.id = pmp.material_id
        WHERE pmp.producer_detail_id = d.producer_detail_id AND m.code = t.material_code
    ) f');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'ALTER TABLE dbo.transform_partial ALTER COLUMN partial_household_tonnage decimal(18,3) NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'ALTER TABLE dbo.transform_partial ALTER COLUMN partial_public_bin_tonnage decimal(18,3) NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'ALTER TABLE dbo.transform_partial ALTER COLUMN partial_smcw_tonnage decimal(18,3) NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_projected_h2] ADD [total_tonnage] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [total_tonnage] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    ALTER TABLE [transform_partial] ADD [partial_total_tonnage] decimal(18,3) NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE dbo.transform_projected_h2 SET total_tonnage = household_tonnage + public_bin_tonnage + ISNULL(hdc_tonnage, 0)');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE dbo.transform_partial
    SET total_tonnage = household_tonnage + public_bin_tonnage + ISNULL(hdc_tonnage, 0),
        partial_total_tonnage = partial_household_tonnage + partial_public_bin_tonnage + ISNULL(partial_hdc_tonnage, 0)');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'ALTER TABLE dbo.transform_projected_h2 ALTER COLUMN total_tonnage decimal(18,3) NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'ALTER TABLE dbo.transform_partial ALTER COLUMN total_tonnage decimal(18,3) NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'ALTER TABLE dbo.transform_partial ALTER COLUMN partial_total_tonnage decimal(18,3) NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'CREATE FUNCTION dbo.ecv931_number(@value decimal(38, 28)) RETURNS nvarchar(50) AS
    BEGIN
        DECLARE @text nvarchar(50) = CONVERT(nvarchar(50), @value);
        SET @text = LEFT(@text, LEN(@text) - PATINDEX(N''%[^0]%'', REVERSE(@text)) + 1);
        RETURN CASE WHEN RIGHT(@text, 1) = N''.'' THEN LEFT(@text, LEN(@text) - 1) ELSE @text END;
    END');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'CREATE FUNCTION dbo.ecv931_country_total(@doc nvarchar(max), @path nvarchar(400), @remove bit) RETURNS nvarchar(max) AS
    BEGIN
        DECLARE @breakdown nvarchar(max) = JSON_QUERY(@doc, @path);
        IF @breakdown IS NULL RETURN @doc;
        IF @remove = 1 RETURN JSON_MODIFY(@doc, @path + N''.Total'', NULL);
        IF JSON_VALUE(@breakdown, N''$.Total'') IS NOT NULL RETURN @doc;
        DECLARE @total decimal(38, 28) = (
            SELECT SUM(CAST([value] AS decimal(38, 28))) FROM OPENJSON(@breakdown)
            WHERE [key] IN (N''England'', N''Wales'', N''Scotland'', N''NorthernIreland''));
        RETURN JSON_MODIFY(@doc, @path, JSON_QUERY(STUFF(@breakdown, LEN(@breakdown), 0, N'',"Total":'' + dbo.ecv931_number(@total))));
    END');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'CREATE FUNCTION dbo.ecv931_country_totals_in_array(@doc nvarchar(max), @arrayPath nvarchar(400), @path nvarchar(400), @remove bit) RETURNS nvarchar(max) AS
    BEGIN
        IF JSON_QUERY(@doc, @arrayPath) IS NULL RETURN @doc;
        DECLARE @elements nvarchar(max) = (
            SELECT N''['' + ISNULL(STRING_AGG(CAST(dbo.ecv931_country_total([value], @path, @remove) AS nvarchar(max)), N'','') WITHIN GROUP (ORDER BY CAST([key] AS int)), N'''') + N'']''
            FROM OPENJSON(@doc, @arrayPath));
        RETURN JSON_MODIFY(@doc, @arrayPath, JSON_QUERY(@elements));
    END');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE dbo.calc_result_lapcap_data SET [lapcap] = dbo.ecv931_country_totals_in_array(dbo.ecv931_country_total(dbo.ecv931_country_total([lapcap], N''$.Total'', 0), N''$.CountryApportionment'', 0), N''$.MaterialCosts'', N''$.Cost'', 0)');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE dbo.calc_result_la_disposal_cost SET [la_disposal_cost] = dbo.ecv931_country_totals_in_array(dbo.ecv931_country_total([la_disposal_cost], N''$.Total.Cost'', 0), N''$.MaterialCosts'', N''$.Detail.Cost'', 0)');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE dbo.calc_result_comms_cost SET [comms_cost] = dbo.ecv931_country_totals_in_array(dbo.ecv931_country_total(dbo.ecv931_country_total(dbo.ecv931_country_total(dbo.ecv931_country_total([comms_cost], N''$.OnePlusFourApportionment'', 0), N''$.CommsCostUkWide'', 0), N''$.CommsCostByCountry'', 0), N''$.Total.Cost'', 0), N''$.MaterialCosts'', N''$.CommsCost.Cost'', 0)');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE dbo.calc_result_one_plus_four_apportionment SET [one_plus_four_apppointment] = dbo.ecv931_country_total(dbo.ecv931_country_total(dbo.ecv931_country_total(dbo.ecv931_country_total([one_plus_four_apppointment], N''$.LaDisposalCost'', 0), N''$.LADataPrepCharge'', 0), N''$.TotalOnePlusFour'', 0), N''$.OnePlusFourApportionment'', 0)');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE dbo.calc_result_parameter_other_cost SET [parameter_other_cost] = dbo.ecv931_country_total(dbo.ecv931_country_total(dbo.ecv931_country_total(dbo.ecv931_country_total([parameter_other_cost], N''$.SaOperatingCost'', 0), N''$.LaDataPrepCharge'', 0), N''$.CountryApportionment'', 0), N''$.SchemeSetupCost'', 0)');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'DROP FUNCTION dbo.ecv931_country_totals_in_array');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'DROP FUNCTION dbo.ecv931_country_total');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'DROP FUNCTION dbo.ecv931_number');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'CREATE FUNCTION dbo.ecv931_round_countries_2dp(@doc nvarchar(max), @path nvarchar(400)) RETURNS nvarchar(max) AS
    BEGIN
        IF JSON_QUERY(@doc, @path) IS NULL RETURN @doc;
        SET @doc = JSON_MODIFY(@doc, @path + N''.England'', CAST(CAST(JSON_VALUE(@doc, @path + N''.England'') AS decimal(38, 28)) AS decimal(38, 2)));
        SET @doc = JSON_MODIFY(@doc, @path + N''.Wales'', CAST(CAST(JSON_VALUE(@doc, @path + N''.Wales'') AS decimal(38, 28)) AS decimal(38, 2)));
        SET @doc = JSON_MODIFY(@doc, @path + N''.Scotland'', CAST(CAST(JSON_VALUE(@doc, @path + N''.Scotland'') AS decimal(38, 28)) AS decimal(38, 2)));
        SET @doc = JSON_MODIFY(@doc, @path + N''.NorthernIreland'', CAST(CAST(JSON_VALUE(@doc, @path + N''.NorthernIreland'') AS decimal(38, 28)) AS decimal(38, 2)));
        RETURN JSON_MODIFY(@doc, @path + N''.Total'', CAST(CAST(JSON_VALUE(@doc, @path + N''.Total'') AS decimal(38, 28)) AS decimal(38, 2)));
    END');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'CREATE FUNCTION dbo.ecv931_round_8dp(@doc nvarchar(max), @path nvarchar(400)) RETURNS nvarchar(max) AS
    BEGIN
        IF JSON_VALUE(@doc, @path) IS NULL RETURN @doc;
        RETURN JSON_MODIFY(@doc, @path, CAST(CAST(JSON_VALUE(@doc, @path) AS decimal(38, 28)) AS decimal(38, 8)));
    END');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE x
    SET comms_cost = dbo.ecv931_round_8dp(dbo.ecv931_round_countries_2dp(JSON_MODIFY(x.comms_cost, ''$.MaterialCosts'', JSON_QUERY(m.materials_json)), ''$.Total.Cost''), ''$.OnePlusFourApportionment.Total'')
    FROM dbo.calc_result_comms_cost x
    CROSS APPLY (
        SELECT ''['' + ISNULL(STRING_AGG(CAST(dbo.ecv931_round_countries_2dp(c.value, ''$.CommsCost.Cost'') AS nvarchar(max)), '','')
                    WITHIN GROUP (ORDER BY CAST(c.[key] AS int)), '''') + '']'' AS materials_json
        FROM OPENJSON(x.comms_cost, ''$.MaterialCosts'') c
    ) m
    WHERE JSON_QUERY(x.comms_cost, ''$.MaterialCosts'') IS NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE dbo.calc_result_lapcap_data SET lapcap = dbo.ecv931_round_8dp(lapcap, ''$.CountryApportionment.Total'')');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE dbo.calc_result_parameter_other_cost SET parameter_other_cost = dbo.ecv931_round_8dp(parameter_other_cost, ''$.CountryApportionment.Total'')');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'UPDATE dbo.calc_result_one_plus_four_apportionment SET one_plus_four_apppointment = dbo.ecv931_round_8dp(one_plus_four_apppointment, ''$.OnePlusFourApportionment.Total'')');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'DROP FUNCTION dbo.ecv931_round_8dp');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC(N'DROP FUNCTION dbo.ecv931_round_countries_2dp');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC sp_rename N'[calc_result_smcw_producer]', N'calc_result_smcw_producer_bk', 'OBJECT';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    EXEC sp_rename N'[calc_result_smcw]', N'calc_result_smcw_bk', 'OBJECT';
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261111000000_RefineStoredCalcResults'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261111000000_RefineStoredCalcResults', N'10.0.11');
END;

COMMIT;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261112000000_AddProducerFeeTotals'
)
BEGIN
    EXEC(N'SET NOCOUNT ON;
    DECLARE @from int = 0, @to int;
    WHILE 1 = 1
    BEGIN
        SET @to = (SELECT MAX(id) FROM (SELECT TOP (5000) id FROM dbo.calc_result_producer_fees WHERE id > @from ORDER BY id) batch);
        IF @to IS NULL BREAK;

        IF EXISTS (SELECT 1 FROM dbo.calc_result_producer_fees WHERE id > @from AND id <= @to AND JSON_VALUE([total], ''$.TotalOnePlus2A2B2CWithBadDebt'') IS NULL)
            UPDATE x
    SET [total] = STUFF(t.doc, LEN(t.doc), 0, '',"TotalOnePlus2A2B2CWithBadDebt":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), ISNULL(o.total, 0)) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.''))
    FROM dbo.calc_result_producer_fees x
    CROSS APPLY (
        SELECT ''['' + STRING_AGG(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(CAST(e.[value] AS nvarchar(max)) COLLATE Latin1_General_100_BIN2, ISNULL(''"FeeWithBadDebtByCountry":'' + f.m0 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"FeeWithBadDebtByCountry":'' + STUFF(f.m0, LEN(f.m0), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m0_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"FeeWithBadDebtByCountry":'' + f.m0 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.m1 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.m1, LEN(f.m1), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m1_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.m1 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"HhTonnage":'' + f.m2 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"HhTonnage":'' + STUFF(f.m2, LEN(f.m2), 0, '',"TotalRamTonnage":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m2_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"HhTonnage":'' + f.m2 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"PbTonnage":'' + f.m3 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"PbTonnage":'' + STUFF(f.m3, LEN(f.m3), 0, '',"TotalRamTonnage":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m3_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"PbTonnage":'' + f.m3 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"HdcTonnage":'' + f.m4 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"HdcTonnage":'' + STUFF(f.m4, LEN(f.m4), 0, '',"TotalRamTonnage":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m4_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"HdcTonnage":'' + f.m4 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"TotalTonnage":'' + f.m5 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"TotalTonnage":'' + STUFF(f.m5, LEN(f.m5), 0, '',"TotalRamTonnage":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m5_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'') + '',"RedAndRedMedical":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m5_total1) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'') + '',"AmberAndAmberMedical":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m5_total2) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'') + '',"GreenAndGreenMedical":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m5_total3) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"TotalTonnage":'' + f.m5 COLLATE Latin1_General_100_BIN2, ''?'')), '','') WITHIN GROUP (ORDER BY CAST(e.[key] AS int)) + '']'' AS materials_json
        FROM OPENJSON(x.[total], ''$.MaterialFees'') e
        CROSS APPLY OPENJSON(e.[value]) WITH (m0 nvarchar(max) ''$.DisposalFee.FeeWithBadDebtByCountry'' AS JSON, m0_England decimal(38, 28) ''$.DisposalFee.FeeWithBadDebtByCountry.England'', m0_Wales decimal(38, 28) ''$.DisposalFee.FeeWithBadDebtByCountry.Wales'', m0_Scotland decimal(38, 28) ''$.DisposalFee.FeeWithBadDebtByCountry.Scotland'', m0_NorthernIreland decimal(38, 28) ''$.DisposalFee.FeeWithBadDebtByCountry.NorthernIreland'', m1 nvarchar(max) ''$.CommFee.Costs.ByCountry'' AS JSON, m1_England decimal(38, 28) ''$.CommFee.Costs.ByCountry.England'', m1_Wales decimal(38, 28) ''$.CommFee.Costs.ByCountry.Wales'', m1_Scotland decimal(38, 28) ''$.CommFee.Costs.ByCountry.Scotland'', m1_NorthernIreland decimal(38, 28) ''$.CommFee.Costs.ByCountry.NorthernIreland'', m2 nvarchar(max) ''$.DisposalFee.HhTonnage'' AS JSON, m2_Red decimal(38, 28) ''$.DisposalFee.HhTonnage.Red'', m2_RedMedical decimal(38, 28) ''$.DisposalFee.HhTonnage.RedMedical'', m2_Amber decimal(38, 28) ''$.DisposalFee.HhTonnage.Amber'', m2_AmberMedical decimal(38, 28) ''$.DisposalFee.HhTonnage.AmberMedical'', m2_Green decimal(38, 28) ''$.DisposalFee.HhTonnage.Green'', m2_GreenMedical decimal(38, 28) ''$.DisposalFee.HhTonnage.GreenMedical'', m3 nvarchar(max) ''$.DisposalFee.PbTonnage'' AS JSON, m3_Red decimal(38, 28) ''$.DisposalFee.PbTonnage.Red'', m3_RedMedical decimal(38, 28) ''$.DisposalFee.PbTonnage.RedMedical'', m3_Amber decimal(38, 28) ''$.DisposalFee.PbTonnage.Amber'', m3_AmberMedical decimal(38, 28) ''$.DisposalFee.PbTonnage.AmberMedical'', m3_Green decimal(38, 28) ''$.DisposalFee.PbTonnage.Green'', m3_GreenMedical decimal(38, 28) ''$.DisposalFee.PbTonnage.GreenMedical'', m4 nvarchar(max) ''$.DisposalFee.HdcTonnage'' AS JSON, m4_Red decimal(38, 28) ''$.DisposalFee.HdcTonnage.Red'', m4_RedMedical decimal(38, 28) ''$.DisposalFee.HdcTonnage.RedMedical'', m4_Amber decimal(38, 28) ''$.DisposalFee.HdcTonnage.Amber'', m4_AmberMedical decimal(38, 28) ''$.DisposalFee.HdcTonnage.AmberMedical'', m4_Green decimal(38, 28) ''$.DisposalFee.HdcTonnage.Green'', m4_GreenMedical decimal(38, 28) ''$.DisposalFee.HdcTonnage.GreenMedical'', m5 nvarchar(max) ''$.DisposalFee.TotalTonnage'' AS JSON, m5_Red decimal(38, 28) ''$.DisposalFee.TotalTonnage.Red'', m5_RedMedical decimal(38, 28) ''$.DisposalFee.TotalTonnage.RedMedical'', m5_Amber decimal(38, 28) ''$.DisposalFee.TotalTonnage.Amber'', m5_AmberMedical decimal(38, 28) ''$.DisposalFee.TotalTonnage.AmberMedical'', m5_Green decimal(38, 28) ''$.DisposalFee.TotalTonnage.Green'', m5_GreenMedical decimal(38, 28) ''$.DisposalFee.TotalTonnage.GreenMedical'') f
        CROSS APPLY (SELECT (SELECT SUM(v) FROM (VALUES (f.m0_England), (f.m0_Wales), (f.m0_Scotland), (f.m0_NorthernIreland)) AS s(v)) AS m0_total0, (SELECT SUM(v) FROM (VALUES (f.m1_England), (f.m1_Wales), (f.m1_Scotland), (f.m1_NorthernIreland)) AS s(v)) AS m1_total0, ISNULL((SELECT SUM(v) FROM (VALUES (f.m2_Red), (f.m2_RedMedical), (f.m2_Amber), (f.m2_AmberMedical), (f.m2_Green), (f.m2_GreenMedical)) AS s(v)), 0) AS m2_total0, ISNULL((SELECT SUM(v) FROM (VALUES (f.m3_Red), (f.m3_RedMedical), (f.m3_Amber), (f.m3_AmberMedical), (f.m3_Green), (f.m3_GreenMedical)) AS s(v)), 0) AS m3_total0, ISNULL((SELECT SUM(v) FROM (VALUES (f.m4_Red), (f.m4_RedMedical), (f.m4_Amber), (f.m4_AmberMedical), (f.m4_Green), (f.m4_GreenMedical)) AS s(v)), 0) AS m4_total0, ISNULL((SELECT SUM(v) FROM (VALUES (f.m5_Red), (f.m5_RedMedical), (f.m5_Amber), (f.m5_AmberMedical), (f.m5_Green), (f.m5_GreenMedical)) AS s(v)), 0) AS m5_total0, ISNULL((SELECT SUM(v) FROM (VALUES (f.m5_Red), (f.m5_RedMedical)) AS s(v)), 0) AS m5_total1, ISNULL((SELECT SUM(v) FROM (VALUES (f.m5_Amber), (f.m5_AmberMedical)) AS s(v)), 0) AS m5_total2, ISNULL((SELECT SUM(v) FROM (VALUES (f.m5_Green), (f.m5_GreenMedical)) AS s(v)), 0) AS m5_total3) n
    ) m
    CROSS APPLY OPENJSON(x.[total]) WITH (s0 nvarchar(max) ''$.LADisposalCostsSection1.ByCountry'' AS JSON, s0_England decimal(38, 28) ''$.LADisposalCostsSection1.ByCountry.England'', s0_Wales decimal(38, 28) ''$.LADisposalCostsSection1.ByCountry.Wales'', s0_Scotland decimal(38, 28) ''$.LADisposalCostsSection1.ByCountry.Scotland'', s0_NorthernIreland decimal(38, 28) ''$.LADisposalCostsSection1.ByCountry.NorthernIreland'', s1 nvarchar(max) ''$.CommsCostsSection2a.ByCountry'' AS JSON, s1_England decimal(38, 28) ''$.CommsCostsSection2a.ByCountry.England'', s1_Wales decimal(38, 28) ''$.CommsCostsSection2a.ByCountry.Wales'', s1_Scotland decimal(38, 28) ''$.CommsCostsSection2a.ByCountry.Scotland'', s1_NorthernIreland decimal(38, 28) ''$.CommsCostsSection2a.ByCountry.NorthernIreland'', s2 nvarchar(max) ''$.CommsCostsSection2b.ByCountry'' AS JSON, s2_England decimal(38, 28) ''$.CommsCostsSection2b.ByCountry.England'', s2_Wales decimal(38, 28) ''$.CommsCostsSection2b.ByCountry.Wales'', s2_Scotland decimal(38, 28) ''$.CommsCostsSection2b.ByCountry.Scotland'', s2_NorthernIreland decimal(38, 28) ''$.CommsCostsSection2b.ByCountry.NorthernIreland'', s3 nvarchar(max) ''$.CommsCostsSection2c.ByCountry'' AS JSON, s3_England decimal(38, 28) ''$.CommsCostsSection2c.ByCountry.England'', s3_Wales decimal(38, 28) ''$.CommsCostsSection2c.ByCountry.Wales'', s3_Scotland decimal(38, 28) ''$.CommsCostsSection2c.ByCountry.Scotland'', s3_NorthernIreland decimal(38, 28) ''$.CommsCostsSection2c.ByCountry.NorthernIreland'', s4 nvarchar(max) ''$.SaOperatingCostsSection3.ByCountry'' AS JSON, s4_England decimal(38, 28) ''$.SaOperatingCostsSection3.ByCountry.England'', s4_Wales decimal(38, 28) ''$.SaOperatingCostsSection3.ByCountry.Wales'', s4_Scotland decimal(38, 28) ''$.SaOperatingCostsSection3.ByCountry.Scotland'', s4_NorthernIreland decimal(38, 28) ''$.SaOperatingCostsSection3.ByCountry.NorthernIreland'', s5 nvarchar(max) ''$.LaDataPrepSection4.ByCountry'' AS JSON, s5_England decimal(38, 28) ''$.LaDataPrepSection4.ByCountry.England'', s5_Wales decimal(38, 28) ''$.LaDataPrepSection4.ByCountry.Wales'', s5_Scotland decimal(38, 28) ''$.LaDataPrepSection4.ByCountry.Scotland'', s5_NorthernIreland decimal(38, 28) ''$.LaDataPrepSection4.ByCountry.NorthernIreland'', s6 nvarchar(max) ''$.SaSetupCostsSection5.ByCountry'' AS JSON, s6_England decimal(38, 28) ''$.SaSetupCostsSection5.ByCountry.England'', s6_Wales decimal(38, 28) ''$.SaSetupCostsSection5.ByCountry.Wales'', s6_Scotland decimal(38, 28) ''$.SaSetupCostsSection5.ByCountry.Scotland'', s6_NorthernIreland decimal(38, 28) ''$.SaSetupCostsSection5.ByCountry.NorthernIreland'', s7 nvarchar(max) ''$.TotalBillBreakdown.ByCountry'' AS JSON, s7_England decimal(38, 28) ''$.TotalBillBreakdown.ByCountry.England'', s7_Wales decimal(38, 28) ''$.TotalBillBreakdown.ByCountry.Wales'', s7_Scotland decimal(38, 28) ''$.TotalBillBreakdown.ByCountry.Scotland'', s7_NorthernIreland decimal(38, 28) ''$.TotalBillBreakdown.ByCountry.NorthernIreland'', invoice decimal(38, 28) ''$.BillingInstruction.SuggestedInvoiceAmount'') f
    CROSS APPLY (SELECT (SELECT SUM(v) FROM (VALUES (f.s0_England), (f.s0_Wales), (f.s0_Scotland), (f.s0_NorthernIreland)) AS s(v)) AS s0_total, (SELECT SUM(v) FROM (VALUES (f.s1_England), (f.s1_Wales), (f.s1_Scotland), (f.s1_NorthernIreland)) AS s(v)) AS s1_total, (SELECT SUM(v) FROM (VALUES (f.s2_England), (f.s2_Wales), (f.s2_Scotland), (f.s2_NorthernIreland)) AS s(v)) AS s2_total, (SELECT SUM(v) FROM (VALUES (f.s3_England), (f.s3_Wales), (f.s3_Scotland), (f.s3_NorthernIreland)) AS s(v)) AS s3_total, (SELECT SUM(v) FROM (VALUES (f.s4_England), (f.s4_Wales), (f.s4_Scotland), (f.s4_NorthernIreland)) AS s(v)) AS s4_total, (SELECT SUM(v) FROM (VALUES (f.s5_England), (f.s5_Wales), (f.s5_Scotland), (f.s5_NorthernIreland)) AS s(v)) AS s5_total, (SELECT SUM(v) FROM (VALUES (f.s6_England), (f.s6_Wales), (f.s6_Scotland), (f.s6_NorthernIreland)) AS s(v)) AS s6_total, (SELECT SUM(v) FROM (VALUES (f.s7_England), (f.s7_Wales), (f.s7_Scotland), (f.s7_NorthernIreland)) AS s(v)) AS s7_total) n
    CROSS APPLY (SELECT (SELECT SUM(v) FROM (VALUES (n.s0_total), (n.s1_total), (n.s2_total), (n.s3_total)) AS s(v)) AS total) o
    CROSS APPLY (SELECT CASE WHEN f.invoice IS NULL THEN x.[total] ELSE JSON_MODIFY(x.[total], ''$.BillingInstruction.SuggestedInvoiceAmount'', CAST(f.invoice AS decimal(38, 2))) END AS doc) i
    CROSS APPLY (SELECT CASE WHEN m.materials_json IS NULL THEN i.doc ELSE JSON_MODIFY(i.doc, ''$.MaterialFees'', JSON_QUERY(m.materials_json)) END AS doc) d
    CROSS APPLY (SELECT REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(d.doc COLLATE Latin1_General_100_BIN2, ISNULL(''"ByCountry":'' + f.s0 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s0, LEN(f.s0), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s0_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s0 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s1 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s1, LEN(f.s1), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s1_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s1 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s2 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s2, LEN(f.s2), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s2_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s2 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s3 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s3, LEN(f.s3), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s3_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s3 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s4 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s4, LEN(f.s4), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s4_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s4 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s5 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s5, LEN(f.s5), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s5_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s5 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s6 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s6, LEN(f.s6), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s6_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s6 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s7 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s7, LEN(f.s7), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s7_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s7 COLLATE Latin1_General_100_BIN2, ''?'')) AS doc) t
    WHERE x.id > @from AND x.id <= @to AND JSON_VALUE(x.[total], ''$.TotalOnePlus2A2B2CWithBadDebt'') IS NULL;

        SET @from = @to;
    END');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261112000000_AddProducerFeeTotals'
)
BEGIN
    EXEC(N'SET NOCOUNT ON;
    DECLARE @from int = 0, @to int;
    WHILE 1 = 1
    BEGIN
        SET @to = (SELECT MAX(id) FROM (SELECT TOP (5000) id FROM dbo.calc_result_producer_fee_detail WHERE id > @from ORDER BY id) batch);
        IF @to IS NULL BREAK;

        IF EXISTS (SELECT 1 FROM dbo.calc_result_producer_fee_detail WHERE id > @from AND id <= @to AND JSON_VALUE([detail], ''$.TotalOnePlus2A2B2CWithBadDebt'') IS NULL)
            UPDATE x
    SET [detail] = STUFF(t.doc, LEN(t.doc), 0, '',"TotalOnePlus2A2B2CWithBadDebt":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), ISNULL(o.total, 0)) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.''))
    FROM dbo.calc_result_producer_fee_detail x
    CROSS APPLY (
        SELECT ''['' + STRING_AGG(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(CAST(e.[value] AS nvarchar(max)) COLLATE Latin1_General_100_BIN2, ISNULL(''"FeeWithBadDebtByCountry":'' + f.m0 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"FeeWithBadDebtByCountry":'' + STUFF(f.m0, LEN(f.m0), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m0_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"FeeWithBadDebtByCountry":'' + f.m0 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.m1 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.m1, LEN(f.m1), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m1_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.m1 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"HhTonnage":'' + f.m2 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"HhTonnage":'' + STUFF(f.m2, LEN(f.m2), 0, '',"TotalRamTonnage":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m2_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"HhTonnage":'' + f.m2 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"PbTonnage":'' + f.m3 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"PbTonnage":'' + STUFF(f.m3, LEN(f.m3), 0, '',"TotalRamTonnage":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m3_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"PbTonnage":'' + f.m3 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"HdcTonnage":'' + f.m4 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"HdcTonnage":'' + STUFF(f.m4, LEN(f.m4), 0, '',"TotalRamTonnage":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m4_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"HdcTonnage":'' + f.m4 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"TotalTonnage":'' + f.m5 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"TotalTonnage":'' + STUFF(f.m5, LEN(f.m5), 0, '',"TotalRamTonnage":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m5_total0) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'') + '',"RedAndRedMedical":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m5_total1) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'') + '',"AmberAndAmberMedical":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m5_total2) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'') + '',"GreenAndGreenMedical":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.m5_total3) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"TotalTonnage":'' + f.m5 COLLATE Latin1_General_100_BIN2, ''?'')), '','') WITHIN GROUP (ORDER BY CAST(e.[key] AS int)) + '']'' AS materials_json
        FROM OPENJSON(x.[detail], ''$.MaterialFees'') e
        CROSS APPLY OPENJSON(e.[value]) WITH (m0 nvarchar(max) ''$.DisposalFee.FeeWithBadDebtByCountry'' AS JSON, m0_England decimal(38, 28) ''$.DisposalFee.FeeWithBadDebtByCountry.England'', m0_Wales decimal(38, 28) ''$.DisposalFee.FeeWithBadDebtByCountry.Wales'', m0_Scotland decimal(38, 28) ''$.DisposalFee.FeeWithBadDebtByCountry.Scotland'', m0_NorthernIreland decimal(38, 28) ''$.DisposalFee.FeeWithBadDebtByCountry.NorthernIreland'', m1 nvarchar(max) ''$.CommFee.Costs.ByCountry'' AS JSON, m1_England decimal(38, 28) ''$.CommFee.Costs.ByCountry.England'', m1_Wales decimal(38, 28) ''$.CommFee.Costs.ByCountry.Wales'', m1_Scotland decimal(38, 28) ''$.CommFee.Costs.ByCountry.Scotland'', m1_NorthernIreland decimal(38, 28) ''$.CommFee.Costs.ByCountry.NorthernIreland'', m2 nvarchar(max) ''$.DisposalFee.HhTonnage'' AS JSON, m2_Red decimal(38, 28) ''$.DisposalFee.HhTonnage.Red'', m2_RedMedical decimal(38, 28) ''$.DisposalFee.HhTonnage.RedMedical'', m2_Amber decimal(38, 28) ''$.DisposalFee.HhTonnage.Amber'', m2_AmberMedical decimal(38, 28) ''$.DisposalFee.HhTonnage.AmberMedical'', m2_Green decimal(38, 28) ''$.DisposalFee.HhTonnage.Green'', m2_GreenMedical decimal(38, 28) ''$.DisposalFee.HhTonnage.GreenMedical'', m3 nvarchar(max) ''$.DisposalFee.PbTonnage'' AS JSON, m3_Red decimal(38, 28) ''$.DisposalFee.PbTonnage.Red'', m3_RedMedical decimal(38, 28) ''$.DisposalFee.PbTonnage.RedMedical'', m3_Amber decimal(38, 28) ''$.DisposalFee.PbTonnage.Amber'', m3_AmberMedical decimal(38, 28) ''$.DisposalFee.PbTonnage.AmberMedical'', m3_Green decimal(38, 28) ''$.DisposalFee.PbTonnage.Green'', m3_GreenMedical decimal(38, 28) ''$.DisposalFee.PbTonnage.GreenMedical'', m4 nvarchar(max) ''$.DisposalFee.HdcTonnage'' AS JSON, m4_Red decimal(38, 28) ''$.DisposalFee.HdcTonnage.Red'', m4_RedMedical decimal(38, 28) ''$.DisposalFee.HdcTonnage.RedMedical'', m4_Amber decimal(38, 28) ''$.DisposalFee.HdcTonnage.Amber'', m4_AmberMedical decimal(38, 28) ''$.DisposalFee.HdcTonnage.AmberMedical'', m4_Green decimal(38, 28) ''$.DisposalFee.HdcTonnage.Green'', m4_GreenMedical decimal(38, 28) ''$.DisposalFee.HdcTonnage.GreenMedical'', m5 nvarchar(max) ''$.DisposalFee.TotalTonnage'' AS JSON, m5_Red decimal(38, 28) ''$.DisposalFee.TotalTonnage.Red'', m5_RedMedical decimal(38, 28) ''$.DisposalFee.TotalTonnage.RedMedical'', m5_Amber decimal(38, 28) ''$.DisposalFee.TotalTonnage.Amber'', m5_AmberMedical decimal(38, 28) ''$.DisposalFee.TotalTonnage.AmberMedical'', m5_Green decimal(38, 28) ''$.DisposalFee.TotalTonnage.Green'', m5_GreenMedical decimal(38, 28) ''$.DisposalFee.TotalTonnage.GreenMedical'') f
        CROSS APPLY (SELECT (SELECT SUM(v) FROM (VALUES (f.m0_England), (f.m0_Wales), (f.m0_Scotland), (f.m0_NorthernIreland)) AS s(v)) AS m0_total0, (SELECT SUM(v) FROM (VALUES (f.m1_England), (f.m1_Wales), (f.m1_Scotland), (f.m1_NorthernIreland)) AS s(v)) AS m1_total0, ISNULL((SELECT SUM(v) FROM (VALUES (f.m2_Red), (f.m2_RedMedical), (f.m2_Amber), (f.m2_AmberMedical), (f.m2_Green), (f.m2_GreenMedical)) AS s(v)), 0) AS m2_total0, ISNULL((SELECT SUM(v) FROM (VALUES (f.m3_Red), (f.m3_RedMedical), (f.m3_Amber), (f.m3_AmberMedical), (f.m3_Green), (f.m3_GreenMedical)) AS s(v)), 0) AS m3_total0, ISNULL((SELECT SUM(v) FROM (VALUES (f.m4_Red), (f.m4_RedMedical), (f.m4_Amber), (f.m4_AmberMedical), (f.m4_Green), (f.m4_GreenMedical)) AS s(v)), 0) AS m4_total0, ISNULL((SELECT SUM(v) FROM (VALUES (f.m5_Red), (f.m5_RedMedical), (f.m5_Amber), (f.m5_AmberMedical), (f.m5_Green), (f.m5_GreenMedical)) AS s(v)), 0) AS m5_total0, ISNULL((SELECT SUM(v) FROM (VALUES (f.m5_Red), (f.m5_RedMedical)) AS s(v)), 0) AS m5_total1, ISNULL((SELECT SUM(v) FROM (VALUES (f.m5_Amber), (f.m5_AmberMedical)) AS s(v)), 0) AS m5_total2, ISNULL((SELECT SUM(v) FROM (VALUES (f.m5_Green), (f.m5_GreenMedical)) AS s(v)), 0) AS m5_total3) n
    ) m
    CROSS APPLY OPENJSON(x.[detail]) WITH (s0 nvarchar(max) ''$.LADisposalCostsSection1.ByCountry'' AS JSON, s0_England decimal(38, 28) ''$.LADisposalCostsSection1.ByCountry.England'', s0_Wales decimal(38, 28) ''$.LADisposalCostsSection1.ByCountry.Wales'', s0_Scotland decimal(38, 28) ''$.LADisposalCostsSection1.ByCountry.Scotland'', s0_NorthernIreland decimal(38, 28) ''$.LADisposalCostsSection1.ByCountry.NorthernIreland'', s1 nvarchar(max) ''$.CommsCostsSection2a.ByCountry'' AS JSON, s1_England decimal(38, 28) ''$.CommsCostsSection2a.ByCountry.England'', s1_Wales decimal(38, 28) ''$.CommsCostsSection2a.ByCountry.Wales'', s1_Scotland decimal(38, 28) ''$.CommsCostsSection2a.ByCountry.Scotland'', s1_NorthernIreland decimal(38, 28) ''$.CommsCostsSection2a.ByCountry.NorthernIreland'', s2 nvarchar(max) ''$.CommsCostsSection2b.ByCountry'' AS JSON, s2_England decimal(38, 28) ''$.CommsCostsSection2b.ByCountry.England'', s2_Wales decimal(38, 28) ''$.CommsCostsSection2b.ByCountry.Wales'', s2_Scotland decimal(38, 28) ''$.CommsCostsSection2b.ByCountry.Scotland'', s2_NorthernIreland decimal(38, 28) ''$.CommsCostsSection2b.ByCountry.NorthernIreland'', s3 nvarchar(max) ''$.CommsCostsSection2c.ByCountry'' AS JSON, s3_England decimal(38, 28) ''$.CommsCostsSection2c.ByCountry.England'', s3_Wales decimal(38, 28) ''$.CommsCostsSection2c.ByCountry.Wales'', s3_Scotland decimal(38, 28) ''$.CommsCostsSection2c.ByCountry.Scotland'', s3_NorthernIreland decimal(38, 28) ''$.CommsCostsSection2c.ByCountry.NorthernIreland'', s4 nvarchar(max) ''$.SaOperatingCostsSection3.ByCountry'' AS JSON, s4_England decimal(38, 28) ''$.SaOperatingCostsSection3.ByCountry.England'', s4_Wales decimal(38, 28) ''$.SaOperatingCostsSection3.ByCountry.Wales'', s4_Scotland decimal(38, 28) ''$.SaOperatingCostsSection3.ByCountry.Scotland'', s4_NorthernIreland decimal(38, 28) ''$.SaOperatingCostsSection3.ByCountry.NorthernIreland'', s5 nvarchar(max) ''$.LaDataPrepSection4.ByCountry'' AS JSON, s5_England decimal(38, 28) ''$.LaDataPrepSection4.ByCountry.England'', s5_Wales decimal(38, 28) ''$.LaDataPrepSection4.ByCountry.Wales'', s5_Scotland decimal(38, 28) ''$.LaDataPrepSection4.ByCountry.Scotland'', s5_NorthernIreland decimal(38, 28) ''$.LaDataPrepSection4.ByCountry.NorthernIreland'', s6 nvarchar(max) ''$.SaSetupCostsSection5.ByCountry'' AS JSON, s6_England decimal(38, 28) ''$.SaSetupCostsSection5.ByCountry.England'', s6_Wales decimal(38, 28) ''$.SaSetupCostsSection5.ByCountry.Wales'', s6_Scotland decimal(38, 28) ''$.SaSetupCostsSection5.ByCountry.Scotland'', s6_NorthernIreland decimal(38, 28) ''$.SaSetupCostsSection5.ByCountry.NorthernIreland'', s7 nvarchar(max) ''$.TotalBillBreakdown.ByCountry'' AS JSON, s7_England decimal(38, 28) ''$.TotalBillBreakdown.ByCountry.England'', s7_Wales decimal(38, 28) ''$.TotalBillBreakdown.ByCountry.Wales'', s7_Scotland decimal(38, 28) ''$.TotalBillBreakdown.ByCountry.Scotland'', s7_NorthernIreland decimal(38, 28) ''$.TotalBillBreakdown.ByCountry.NorthernIreland'', invoice decimal(38, 28) ''$.BillingInstruction.SuggestedInvoiceAmount'') f
    CROSS APPLY (SELECT (SELECT SUM(v) FROM (VALUES (f.s0_England), (f.s0_Wales), (f.s0_Scotland), (f.s0_NorthernIreland)) AS s(v)) AS s0_total, (SELECT SUM(v) FROM (VALUES (f.s1_England), (f.s1_Wales), (f.s1_Scotland), (f.s1_NorthernIreland)) AS s(v)) AS s1_total, (SELECT SUM(v) FROM (VALUES (f.s2_England), (f.s2_Wales), (f.s2_Scotland), (f.s2_NorthernIreland)) AS s(v)) AS s2_total, (SELECT SUM(v) FROM (VALUES (f.s3_England), (f.s3_Wales), (f.s3_Scotland), (f.s3_NorthernIreland)) AS s(v)) AS s3_total, (SELECT SUM(v) FROM (VALUES (f.s4_England), (f.s4_Wales), (f.s4_Scotland), (f.s4_NorthernIreland)) AS s(v)) AS s4_total, (SELECT SUM(v) FROM (VALUES (f.s5_England), (f.s5_Wales), (f.s5_Scotland), (f.s5_NorthernIreland)) AS s(v)) AS s5_total, (SELECT SUM(v) FROM (VALUES (f.s6_England), (f.s6_Wales), (f.s6_Scotland), (f.s6_NorthernIreland)) AS s(v)) AS s6_total, (SELECT SUM(v) FROM (VALUES (f.s7_England), (f.s7_Wales), (f.s7_Scotland), (f.s7_NorthernIreland)) AS s(v)) AS s7_total) n
    CROSS APPLY (SELECT (SELECT SUM(v) FROM (VALUES (n.s0_total), (n.s1_total), (n.s2_total), (n.s3_total)) AS s(v)) AS total) o
    CROSS APPLY (SELECT CASE WHEN f.invoice IS NULL THEN x.[detail] ELSE JSON_MODIFY(x.[detail], ''$.BillingInstruction.SuggestedInvoiceAmount'', CAST(f.invoice AS decimal(38, 2))) END AS doc) i
    CROSS APPLY (SELECT CASE WHEN m.materials_json IS NULL THEN i.doc ELSE JSON_MODIFY(i.doc, ''$.MaterialFees'', JSON_QUERY(m.materials_json)) END AS doc) d
    CROSS APPLY (SELECT REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(d.doc COLLATE Latin1_General_100_BIN2, ISNULL(''"ByCountry":'' + f.s0 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s0, LEN(f.s0), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s0_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s0 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s1 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s1, LEN(f.s1), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s1_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s1 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s2 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s2, LEN(f.s2), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s2_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s2 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s3 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s3, LEN(f.s3), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s3_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s3 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s4 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s4, LEN(f.s4), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s4_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s4 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s5 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s5, LEN(f.s5), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s5_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s5 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s6 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s6, LEN(f.s6), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s6_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s6 COLLATE Latin1_General_100_BIN2, ''?'')), ISNULL(''"ByCountry":'' + f.s7 COLLATE Latin1_General_100_BIN2, ''?''), COALESCE(''"ByCountry":'' + STUFF(f.s7, LEN(f.s7), 0, '',"Total":'' + REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), n.s7_total) COLLATE Latin1_General_100_BIN2, ''0'', '' '')), '' '', ''0''), ''.'', '' '')), '' '', ''.'')) COLLATE Latin1_General_100_BIN2, ''"ByCountry":'' + f.s7 COLLATE Latin1_General_100_BIN2, ''?'')) AS doc) t
    WHERE x.id > @from AND x.id <= @to AND JSON_VALUE(x.[detail], ''$.TotalOnePlus2A2B2CWithBadDebt'') IS NULL;

        SET @from = @to;
    END');
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261112000000_AddProducerFeeTotals'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261112000000_AddProducerFeeTotals', N'10.0.11');
END;
GO

