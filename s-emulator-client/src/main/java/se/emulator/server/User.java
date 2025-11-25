package se.emulator.server;

import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicLong;

/**
 * Represents a user in the S-Emulator system.
 * Contains user information, credit balance, and execution statistics.
 */
public class User {
    private final String username;
    private final AtomicLong credits;
    private final AtomicInteger mainPrograms;
    private final AtomicInteger helperFunctions;
    private final AtomicLong totalCreditsUsed;
    private final AtomicInteger executionCount;
    private final long loginTime;
    
    public User(String username, long initialCredits) {
        this.username = username;
        this.credits = new AtomicLong(initialCredits);
        this.mainPrograms = new AtomicInteger(0);
        this.helperFunctions = new AtomicInteger(0);
        this.totalCreditsUsed = new AtomicLong(0);
        this.executionCount = new AtomicInteger(0);
        this.loginTime = System.currentTimeMillis();
    }
    
    // Getters
    public String getUsername() { return username; }
    public long getCredits() { return credits.get(); }
    public int getMainPrograms() { return mainPrograms.get(); }
    public int getHelperFunctions() { return helperFunctions.get(); }
    public long getTotalCreditsUsed() { return totalCreditsUsed.get(); }
    public int getExecutionCount() { return executionCount.get(); }
    public long getLoginTime() { return loginTime; }
    
    // Credit management
    public boolean deductCredits(long amount) {
        long current = credits.get();
        if (current >= amount) {
            credits.addAndGet(-amount);
            totalCreditsUsed.addAndGet(amount);
            return true;
        }
        return false;
    }
    
    public void addCredits(long amount) {
        credits.addAndGet(amount);
    }
    
    // Statistics updates
    public void incrementMainPrograms() {
        mainPrograms.incrementAndGet();
    }
    
    public void incrementHelperFunctions() {
        helperFunctions.incrementAndGet();
    }
    
    public void incrementExecutions() {
        executionCount.incrementAndGet();
    }
    
    @Override
    public boolean equals(Object obj) {
        if (this == obj) return true;
        if (obj == null || getClass() != obj.getClass()) return false;
        User user = (User) obj;
        return username.equals(user.username);
    }
    
    @Override
    public int hashCode() {
        return username.hashCode();
    }
    
    @Override
    public String toString() {
        return "User{" +
                "username='" + username + '\'' +
                ", credits=" + credits.get() +
                ", mainPrograms=" + mainPrograms.get() +
                ", helperFunctions=" + helperFunctions.get() +
                ", totalCreditsUsed=" + totalCreditsUsed.get() +
                ", executionCount=" + executionCount.get() +
                '}';
    }
}
