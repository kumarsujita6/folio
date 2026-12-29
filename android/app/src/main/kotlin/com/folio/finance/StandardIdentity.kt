package com.folio.finance

internal object StandardIdentity {
    const val signer = "7825c6bad408d1dd4685514cb89bfe0c97104690cd10c656ccb7934a62a7503a"
    fun accept(pkg: String, actual: String?, expected: String?, next: Int, current: Int, archive: String?, installed: String?) =
        pkg == "com.folio.finance" && actual != null && (expected == null || expected == actual) &&
            next > current && archive == signer && installed == signer
}
