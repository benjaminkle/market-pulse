package fida.sub.stock.collector;

import java.io.IOException;
import java.sql.SQLException;

import junit.framework.Test;
import junit.framework.TestCase;
import junit.framework.TestSuite;

/**
 * Unit test for simple App.
 */
public class AppTest 
    extends TestCase
{
    /**
     * Create the test case
     *
     * @param testName name of the test case
     */
    public AppTest( String testName )
    {
        super( testName );
    }

    /**
     * @return the suite of tests being tested
     */
    public static Test suite()
    {
        return new TestSuite( AppTest.class );
    }

    /**
     * Rigourous Test :-)
     * @throws SQLException 
     * @throws InterruptedException 
     * @throws IOException 
     */
    public void testApp() throws IOException, InterruptedException, SQLException
    {
        assertTrue( true );
        StockCollector stockCollector = new StockCollector();
        stockCollector.collect("https://companiesmarketcap.com/", "test", "test");
    }
}
