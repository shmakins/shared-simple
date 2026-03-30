//
// Created by Denys Fisher on 29.03.2025.
//

#ifndef SHARED_H
#define SHARED_H

#include "oa_hash.h"
#include <pthread.h>
#include <stdint.h>
#define NAME_MAX 255

/** shared memory control block representation
 * control block is used for synchronizing access to shared memory and storing its metadata
 * it is fixed size and should never be resizes or reallocated
 * data_size - size of dynamic shared memory where hash table is stored
 * name - file name of dynamic shared memory (without /dev/shm)
 * lock - mutex for synchronizing access to shared memory
 */
typedef struct shm_control_block {
    ATOMIC(uint64_t) data_size;
    char name[NAME_MAX];
    pthread_mutex_t lock;
} shm_control_block;

/** shared memory chunk representation
 * data - pointer to memory
 * size - size of memory in bytes
 */
typedef struct shm_mem_chunk {
    void *data;
    size_t size;
} shm_mem_chunk;

/** the main structure representing a process working with shared memory
 * cntrl_blk - control block in shared memory
 * data_blk - data block in shared memory
 * table - hash table in shared memory
 */
typedef struct {
    shm_mem_chunk cntrl_blk;
    shm_mem_chunk data_blk;
    HashTable table;
} process;

/** opens shared memory with given name and size, creates it if not exists
 * @param mem_chunk struct shm_mem_chunk*, filled if function succeeds, otherwise remains unchanged
 * @param name string with shared memory name, must start with '/', max length NAME_MAX
 * @param mem_size size of shared memory to create, must be greater than 0
 * @return -1 if error occurred, 0 if shared memory opened successfully
 */
int open_shared_memory(shm_mem_chunk *mem_chunk, const char *name, size_t mem_size);

/** checks if shared memory is initialized, if not try to lock it for initialization
 *
 * @param blk pointer to shared memory control block
 * @param timeout_ms timeout in milliseconds to wait for initialization by other process
 * @return -1 if timeout occurred, 0 if locked already initialized, 1 if locked and ready for initialization
 */
int try_lock_shm_for_init(shm_control_block *blk, uint64_t timeout_ms);
/** copies existing hash table to local memory, resizes shared memory and copies table back
 *
 * @param cntrl_blk shm_control_block* control block of shared memory
 * @param data_blk shm_mem_chunk*
 * @param new_capacities new capacities for hash table
 * @return 0 if success, -1 if error occurred
 */
int reallocate (shm_control_block* cntrl_blk, shm_mem_chunk* data_blk, HashTable* table, Sizes new_capacities);
/** maps existing sh
 *
 */
int open_table_in_shm(process *p);

int init_shared_mutex(pthread_mutex_t *mutex);

int shared_lock(pthread_mutex_t *mutex);

int init_shm_control_block(shm_control_block *blk, const char *name, size_t size);

void destroy_shm_control_block(shm_control_block *blk);

void *create_shared_memory(int fd, size_t size);

#endif //SHARED_H
