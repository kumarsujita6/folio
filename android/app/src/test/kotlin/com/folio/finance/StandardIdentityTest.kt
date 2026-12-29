package com.folio.finance

import org.junit.Assert.*
import org.junit.Test

class StandardIdentityTest {
    @Test fun checksInstalledAndCandidate() {
        val s = StandardIdentity.signer
        fun valid(pkg: String = "com.folio.finance", signature: String? = s, previous: String? = s, code: Int = 2018) =
            StandardIdentity.accept(pkg, "3.0.0", "3.0.0", code, 2017, signature, previous)
        assertTrue(valid())
        assertFalse(valid(pkg = "com.example.other"))
        assertFalse(valid(signature = "wrong"))
        assertFalse(valid(previous = null))
        assertFalse(valid(code = 2017))
    }
}
