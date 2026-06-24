package fida.core;

import junit.framework.Test;
import junit.framework.TestCase;
import junit.framework.TestSuite;

public class FidaTest
    extends TestCase
{
    public FidaTest( String testName )
    {
        super( testName );
    }

    public static Test suite()
    {
        return new TestSuite( FidaTest.class );
    }

    public void testFida()
    {
        assertTrue( true );
    }
}
