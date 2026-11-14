<template>
  <div class="max-w-6xl mx-auto space-y-6">
    <div class="flex flex-wrap justify-between items-center gap-4">
      <div class="flex items-center gap-3">
        <h2 class="text-2xl font-bold text-gray-800">
          {{ isArchiveView ? 'Álbumes Archivados' : 'Mis Colecciones' }}
        </h2>
        <span 
          v-if="!loading" 
          class="bg-gray-200 text-gray-700 text-xs font-bold px-2.5 py-0.5 rounded-full"
        >
          {{ collections.length }}
        </span>
      </div>

      <button 
        v-if="!isArchiveView"
        @click="$emit('create')" 
        class="bg-blue-600 hover:bg-blue-700 text-white font-bold text-sm px-4 py-2 rounded-xl shadow transition cursor-pointer"
      >
        + Nueva Colección
      </button>
    </div>

    <div v-if="loading" class="text-center py-12 text-gray-500 font-semibold">
      Cargando colecciones...
    </div>

    <div v-else-if="collections.length === 0" class="bg-white p-12 rounded-2xl text-center border border-gray-200">
      <p class="text-gray-500 mb-4 text-lg">
        {{ isArchiveView 
          ? 'No tienes ningún álbum archivado.' 
          : 'Aún no has creado ninguna colección de cromos.' 
        }}
      </p>
      <button 
        v-if="!isArchiveView"
        @click="$emit('create')" 
        class="bg-blue-600 text-white font-bold px-5 py-2.5 rounded-xl shadow hover:bg-blue-700 transition cursor-pointer"
      >
        Crear la primera colección
      </button>
    </div>

    <div v-else class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
      <div 
        v-for="col in collections" 
        :key="col.id"
        class="bg-white rounded-2xl border border-gray-100 shadow-sm hover:shadow-md transition overflow-hidden flex flex-col justify-between"
      >
        <div class="p-5 flex gap-4">
          <!-- Portada clicable -->
          <img 
            v-if="col.image_url" 
            :src="col.image_url" 
            :alt="col.title"
            @click="$emit('select', col.id)"
            class="w-24 h-32 object-cover rounded-lg shadow-sm border border-gray-200 flex-shrink-0 cursor-pointer hover:opacity-85 transition" 
          />
          <div 
            v-else 
            @click="$emit('select', col.id)"
            class="w-24 h-32 bg-gray-100 rounded-lg border-2 border-dashed border-gray-300 flex items-center justify-center text-gray-400 font-bold flex-shrink-0 text-xs text-center p-2 cursor-pointer hover:border-blue-400 hover:text-blue-500 transition"
          >
            Sin Portada
          </div>

          <!-- Información -->
          <div class="flex-1 min-w-0 flex flex-col justify-between">
            <div>
              <span class="inline-block bg-blue-100 text-blue-800 text-xs font-bold px-2 py-0.5 rounded-full mb-1">
                {{ col.owner }}
              </span>
              <h3 class="font-bold text-gray-800 text-lg truncate" :title="col.title">{{ col.title }}</h3>
              <p class="text-xs text-gray-500 line-clamp-2 mt-1">{{ col.description || 'Sin descripción' }}</p>
            </div>

            <!-- Progreso -->
            <div class="mt-3">
              <div class="flex justify-between text-xs text-gray-600 font-semibold mb-1">
                <span>Progreso</span>
                <span>{{ col.progressPercentage }}%</span>
              </div>
              <div class="w-full bg-gray-200 rounded-full h-2 overflow-hidden">
                <div 
                  class="bg-emerald-500 h-2 rounded-full transition-all duration-300"
                  :style="{ width: `${col.progressPercentage}%` }"
                ></div>
              </div>
            </div>
          </div>
        </div>

        <!-- Barra de acciones de tarjeta -->
        <div class="bg-gray-50 px-4 py-3 border-t border-gray-100 flex justify-between items-center gap-2">
          <div class="flex items-center gap-3">
            <button 
              @click="$emit('edit', col.id)" 
              title="Editar colección"
              class="text-xs font-bold text-gray-600 hover:text-blue-600 transition cursor-pointer"
            >
              ✏️ Editar
            </button>

            <button 
              @click="toggleArchive(col)" 
              :title="isArchiveView ? 'Restaurar a la lista principal' : 'Archivar colección'"
              class="text-xs font-bold text-gray-600 hover:text-amber-600 transition cursor-pointer"
            >
              {{ isArchiveView ? '📤 Restaurar' : '📦 Archivar' }}
            </button>

            <button 
              @click="deleteCollection(col)" 
              title="Eliminar colección permanentemente"
              aria-label="Eliminar colección"
              class="text-xs font-bold text-gray-400 hover:text-red-600 transition cursor-pointer"
            >
              🗑️
            </button>
          </div>

          <button 
            @click="$emit('select', col.id)" 
            class="bg-emerald-600 hover:bg-emerald-700 text-white font-bold text-xs px-3.5 py-1.5 rounded-lg transition cursor-pointer flex-shrink-0"
          >
            Abrir →
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted, watch } from 'vue'
import { supabase } from '../supabase'

const props = defineProps({
  isArchiveView: {
    type: Boolean,
    default: false
  }
})

defineEmits(['select', 'create', 'edit'])

const loading = ref(true)
const collections = ref([])

const loadCollections = async () => {
  loading.value = true
  try {
    const { data: cols, error: colErr } = await supabase
      .from('collections')
      .select('*')
      .eq('is_archived', props.isArchiveView)
      .order('created_at', { ascending: false })

    if (colErr) throw colErr

    const collectionsWithProgress = await Promise.all((cols || []).map(async (col) => {
      const { data: groups } = await supabase
        .from('special_groups')
        .select('total')
        .eq('collection_id', col.id)
      
      const totalSpecial = (groups || []).reduce((acc, g) => acc + g.total, 0)
      const totalStickers = col.total_regular + totalSpecial

      const { data: prog } = await supabase
        .from('progress')
        .select('acquired')
        .eq('collection_id', col.id)
        .maybeSingle()

      const acquiredCount = prog?.acquired?.length || 0
      const pct = totalStickers > 0 ? Math.round((acquiredCount / totalStickers) * 100) : 0

      return {
        ...col,
        progressPercentage: pct
      }
    }))

    collections.value = collectionsWithProgress
  } catch (err) {
    console.error('Error cargando catálogo:', err)
  } finally {
    loading.value = false
  }
}

const toggleArchive = async (col) => {
  const newStatus = !col.is_archived
  try {
    const { error } = await supabase
      .from('collections')
      .update({ is_archived: newStatus })
      .eq('id', col.id)

    if (error) throw error
    collections.value = collections.value.filter(c => c.id !== col.id)
  } catch (err) {
    console.error('Error actualizando estado de archivo:', err)
    alert('No se pudo cambiar el estado del álbum.')
  }
}

const deleteCollection = async (col) => {
  const confirmed = window.confirm(
    `¿Seguro que quieres eliminar "${col.title}"? Se borrarán todos sus cromos y progreso de forma permanente.`
  )
  if (!confirmed) return

  try {
    const { error } = await supabase
      .from('collections')
      .delete()
      .eq('id', col.id)

    if (error) throw error
    collections.value = collections.value.filter(c => c.id !== col.id)
  } catch (err) {
    console.error('Error eliminando colección:', err)
    alert('No se pudo eliminar la colección.')
  }
}

onMounted(loadCollections)
watch(() => props.isArchiveView, loadCollections)
</script>