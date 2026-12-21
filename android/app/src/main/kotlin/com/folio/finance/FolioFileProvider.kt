package com.folio.finance

import androidx.core.content.FileProvider

/**
 * Dedicated FileProvider subclass scoped strictly to `cacheDir/updates/`
 * (`${applicationId}.folio_updater_provider`) so manifest merging and device
 * installs never collide with any plugin or app using default `FileProvider`.
 */
class FolioFileProvider : FileProvider()
